from flask import Flask, jsonify, request
from database import get_connection

app = Flask(__name__)


# Common function to execute SELECT queries
def fetch_data(query, params=()):
    connection = get_connection()
    cursor = connection.cursor(dictionary=True)

    try:
        cursor.execute(query, params)
        return cursor.fetchall()
    finally:
        cursor.close()
        connection.close()


# Home API
@app.route("/")
def home():
    return jsonify({
        "message": "Career Compass API is working!"
    })


# Education levels
@app.route("/education")
def education():
    return jsonify(fetch_data(
        "SELECT * FROM EducationLevel"
    ))


# Available majors
@app.route("/majors")
def majors():
    return jsonify(fetch_data(
        "SELECT * FROM Major"
    ))


# Available interests
@app.route("/interests")
def interests():
    return jsonify(fetch_data(
        "SELECT * FROM Interest"
    ))


# Available skills
@app.route("/skills")
def skills():
    return jsonify(fetch_data(
        "SELECT * FROM Skill"
    ))


# Available careers
@app.route("/careers")
def careers():
    return jsonify(fetch_data(
        "SELECT * FROM Career"
    ))


# Student profile
@app.route("/profile/<int:user_id>")
def profile(user_id):
    data = fetch_data("""
        SELECT u.UserID, u.Name, u.Age,
               e.LevelName, m.MajorName,
               u.StudyTime
        FROM UserProfile u
        JOIN EducationLevel e
            ON u.EducationLevelID = e.EducationLevelID
        JOIN Major m
            ON u.MajorID = m.MajorID
        WHERE u.UserID = %s
    """, (user_id,))

    if not data:
        return jsonify({"error": "User not found"}), 404

    return jsonify(data[0])


# Career recommendations based on skill levels
@app.route("/recommendations/<int:user_id>")
def recommendations(user_id):
    data = fetch_data("""
        SELECT c.CareerID,
               c.CareerName,
               c.CareerDescription,
               ROUND(
                   100.0 * SUM(
                       CASE
                           WHEN FIELD(us.SkillLevel,
                               'Beginner',
                               'Intermediate',
                               'Advanced')
                           >= FIELD(cs.RequiredLevel,
                               'Beginner',
                               'Intermediate',
                               'Advanced')
                           THEN 1 ELSE 0
                       END
                   ) / COUNT(cs.SkillID), 2
               ) AS MatchScore

        FROM Career c
        JOIN CareerSkill cs
            ON c.CareerID = cs.CareerID
        LEFT JOIN UserSkill us
            ON cs.SkillID = us.SkillID
            AND us.UserID = %s

        GROUP BY c.CareerID,
                 c.CareerName,
                 c.CareerDescription

        ORDER BY MatchScore DESC, c.CareerID
    """, (user_id,))

    return jsonify(data)


# Skill gap analysis
@app.route("/skillgap/<int:user_id>/<int:career_id>")
def skillgap(user_id, career_id):

    data = fetch_data("""
        SELECT s.SkillName,
               cs.RequiredLevel,
               us.SkillLevel AS CurrentLevel,

               CASE
                   WHEN us.SkillID IS NULL
                       THEN 'Missing'
                   WHEN FIELD(us.SkillLevel,
                       'Beginner',
                       'Intermediate',
                       'Advanced')
                   < FIELD(cs.RequiredLevel,
                       'Beginner',
                       'Intermediate',
                       'Advanced')
                       THEN 'Needs Improvement'
                   ELSE 'Completed'
               END AS SkillStatus

        FROM CareerSkill cs
        JOIN Skill s
            ON cs.SkillID = s.SkillID
        LEFT JOIN UserSkill us
            ON cs.SkillID = us.SkillID
            AND us.UserID = %s

        WHERE cs.CareerID = %s
    """, (user_id, career_id))

    return jsonify(data)


# Learning roadmap
@app.route("/roadmap/<int:user_id>/<int:career_id>")
def roadmap(user_id, career_id):

    data = fetch_data("""
        SELECT rs.StepID,
               rs.StepNumber,
               rs.StepTitle,
               rs.EstimatedHours,
               COALESCE(p.Status, 'Not Started')
                   AS Status

        FROM LearningRoadmap lr
        JOIN RoadmapStep rs
            ON lr.RoadmapID = rs.RoadmapID
        LEFT JOIN UserRoadmapProgress p
            ON rs.StepID = p.StepID
            AND p.UserID = %s

        WHERE lr.CareerID = %s
        ORDER BY lr.RoadmapID, rs.StepNumber
    """, (user_id, career_id))

    return jsonify(data)

# Create a new student profile
@app.route("/profile", methods=["POST"])
def create_profile():

    data = request.get_json(silent=True)

    if not isinstance(data, dict):
        return jsonify({"error": "Invalid JSON"}), 400

    name = data.get("Name", "")
    age = data.get("Age")
    education = data.get("EducationLevelID")
    major = data.get("MajorID")
    study_time = data.get("StudyTime")
    interests = data.get("Interests", [])
    skills = data.get("Skills", [])

    if not isinstance(name, str) or not name.strip():
        return jsonify({"error": "Name is required"}), 400

    if len(name.strip()) > 100:
        return jsonify({"error": "Name is too long"}), 400

    if type(age) is not int or not 1 <= age <= 120:
        return jsonify({"error": "Invalid age"}), 400

    if type(study_time) is not int or not 0 <= study_time <= 24:
        return jsonify({"error": "Invalid study time"}), 400

    if type(education) is not int or type(major) is not int:
        return jsonify({"error": "Select education and major"}), 400

    if not isinstance(interests, list) or not isinstance(skills, list):
        return jsonify({"error": "Invalid interests or skills"}), 400

    if any(type(i) is not int for i in interests):
        return jsonify({"error": "Invalid interest"}), 400

    for skill in skills:
        if not isinstance(skill, dict):
            return jsonify({"error": "Invalid skill"}), 400

        if type(skill.get("SkillID")) is not int:
            return jsonify({"error": "Invalid skill ID"}), 400

        if skill.get("SkillLevel") not in (
            "Beginner", "Intermediate", "Advanced"
        ):
            return jsonify({"error": "Invalid skill level"}), 400

    connection = get_connection()
    cursor = connection.cursor()

    try:
        cursor.execute("""
            INSERT INTO UserProfile
            (Name, Age, EducationLevelID, MajorID, StudyTime)
            VALUES (%s, %s, %s, %s, %s)
        """, (name.strip(), age, education, major, study_time))

        user_id = cursor.lastrowid

        for interest_id in interests:
            cursor.execute("""
                INSERT INTO UserInterest
                VALUES (%s, %s)
            """, (user_id, interest_id))

        for skill in skills:
            cursor.execute("""
                INSERT INTO UserSkill
                VALUES (%s, %s, %s)
            """, (
                user_id,
                skill["SkillID"],
                skill["SkillLevel"]
            ))

        connection.commit()

        return jsonify({
            "message": "Profile created successfully",
            "UserID": user_id
        }), 201

    except Exception:
        connection.rollback()
        app.logger.exception("Profile creation failed")
        return jsonify({"error": "Unable to save profile"}), 400

    finally:
        cursor.close()
        connection.close()


# Update learning roadmap progress
@app.route("/progress", methods=["POST"])
def update_progress():

    data = request.get_json(silent=True)

    if not isinstance(data, dict):
        return jsonify({"error": "Invalid JSON"}), 400

    user_id = data.get("UserID")
    step_id = data.get("StepID")
    status = data.get("Status")

    if type(user_id) is not int or type(step_id) is not int:
        return jsonify({"error": "Invalid user or step"}), 400

    if status not in (
        "Not Started", "In Progress", "Completed"
    ):
        return jsonify({"error": "Invalid status"}), 400

    connection = get_connection()
    cursor = connection.cursor()

    try:
        cursor.execute("""
            INSERT INTO UserRoadmapProgress
            (UserID, StepID, Status, CompletedAt)
            VALUES (
                %s, %s, %s,
                IF(%s = 'Completed', NOW(), NULL)
            )
            ON DUPLICATE KEY UPDATE
                Status = %s,
                CompletedAt =
                    IF(%s = 'Completed', NOW(), NULL)
        """, (
            user_id, step_id, status,
            status, status, status
        ))

        connection.commit()

        return jsonify({
            "message": "Progress updated successfully"
        })

    except Exception:
        connection.rollback()
        app.logger.exception("Progress update failed")
        return jsonify({"error": "Unable to update progress"}), 400

    finally:
        cursor.close()
        connection.close()


# Start Flask server
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)