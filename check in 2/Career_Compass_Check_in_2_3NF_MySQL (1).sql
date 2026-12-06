-- Shraddha Career Compass: Check-in 2, normalized 3NF schema (MySQL 8)
CREATE DATABASE IF NOT EXISTS ShraddhaCareerCompassDB;
USE ShraddhaCareerCompassDB;
-- Execute in a fresh schema, or drop existing tables in reverse FK order first.
CREATE TABLE EducationLevel (EducationLevelID INT PRIMARY KEY, LevelName VARCHAR(50) NOT NULL UNIQUE);
CREATE TABLE Major (MajorID INT PRIMARY KEY, MajorName VARCHAR(100) NOT NULL UNIQUE);
CREATE TABLE UserProfile (UserID INT PRIMARY KEY, Name VARCHAR(100) NOT NULL, Age INT, EducationLevelID INT NOT NULL, MajorID INT NOT NULL, StudyTime INT,
 CONSTRAINT chk_age CHECK (Age BETWEEN 1 AND 120), CONSTRAINT chk_study CHECK (StudyTime >= 0),
 FOREIGN KEY(EducationLevelID) REFERENCES EducationLevel(EducationLevelID), FOREIGN KEY(MajorID) REFERENCES Major(MajorID));
CREATE TABLE Interest (InterestID INT PRIMARY KEY, InterestName VARCHAR(100) NOT NULL UNIQUE);
CREATE TABLE UserInterest (UserID INT NOT NULL,InterestID INT NOT NULL,PRIMARY KEY(UserID,InterestID),
 FOREIGN KEY(UserID) REFERENCES UserProfile(UserID), FOREIGN KEY(InterestID) REFERENCES Interest(InterestID));
CREATE TABLE Skill (SkillID INT PRIMARY KEY, SkillName VARCHAR(100) NOT NULL UNIQUE);
CREATE TABLE UserSkill (UserID INT NOT NULL,SkillID INT NOT NULL,SkillLevel VARCHAR(20) NOT NULL,
 PRIMARY KEY(UserID,SkillID), FOREIGN KEY(UserID) REFERENCES UserProfile(UserID), FOREIGN KEY(SkillID) REFERENCES Skill(SkillID),
 CONSTRAINT chk_user_level CHECK(SkillLevel IN ('Beginner','Intermediate','Advanced')));
CREATE TABLE Career (CareerID INT PRIMARY KEY,CareerName VARCHAR(100) NOT NULL UNIQUE,CareerDescription VARCHAR(255) NOT NULL);
CREATE TABLE CareerRecommendation (RecommendationID INT PRIMARY KEY,UserID INT NOT NULL,CareerID INT NOT NULL,MatchScore DECIMAL(5,2),Reason VARCHAR(255),CreatedAt DATETIME NOT NULL,
 FOREIGN KEY(UserID) REFERENCES UserProfile(UserID),FOREIGN KEY(CareerID) REFERENCES Career(CareerID),CHECK(MatchScore BETWEEN 0 AND 100));
CREATE TABLE CareerSkill (CareerID INT NOT NULL,SkillID INT NOT NULL,RequiredLevel VARCHAR(20) NOT NULL,Importance VARCHAR(20) NOT NULL,
 PRIMARY KEY(CareerID,SkillID),FOREIGN KEY(CareerID) REFERENCES Career(CareerID),FOREIGN KEY(SkillID) REFERENCES Skill(SkillID),
 CHECK(RequiredLevel IN ('Beginner','Intermediate','Advanced')),CHECK(Importance IN ('Low','Medium','High')));
CREATE TABLE LearningRoadmap (RoadmapID INT PRIMARY KEY,CareerID INT NOT NULL,Title VARCHAR(150) NOT NULL,Description VARCHAR(255),FOREIGN KEY(CareerID) REFERENCES Career(CareerID));
CREATE TABLE RoadmapStep (StepID INT PRIMARY KEY,RoadmapID INT NOT NULL,SkillID INT,StepNumber INT NOT NULL,StepTitle VARCHAR(150) NOT NULL,EstimatedHours INT,
 FOREIGN KEY(RoadmapID) REFERENCES LearningRoadmap(RoadmapID),FOREIGN KEY(SkillID) REFERENCES Skill(SkillID),
 UNIQUE(RoadmapID,StepNumber),CHECK(StepNumber > 0),CHECK(EstimatedHours >= 0));
CREATE TABLE UserRoadmapProgress (UserID INT NOT NULL, StepID INT NOT NULL,Status VARCHAR(20) NOT NULL,CompletedAt DATETIME,
 PRIMARY KEY(UserID,StepID),FOREIGN KEY(UserID) REFERENCES UserProfile(UserID),FOREIGN KEY(StepID) REFERENCES RoadmapStep(StepID),
 CHECK(Status IN ('Not Started','In Progress','Completed')));
-- Consistent demonstration data carried from Check-in 1: Alex, Undergraduate CS, Data/Technology,
-- Python and Excel, 2 hours/day, Data Analyst, missing SQL/Power BI/Statistics.
INSERT INTO EducationLevel VALUES(2,'Undergraduate');
INSERT INTO Major VALUES(1,'Computer Science');
INSERT INTO UserProfile VALUES(1,'Alex',20,2,1,2);
INSERT INTO Interest VALUES(1,'Data'),(2,'Technology');
INSERT INTO UserInterest VALUES(1,1),(1,2);
INSERT INTO Skill VALUES (101,'Python'),(102,'SQL'),(103,'Excel'),(104,'Power BI'),(105,'Statistics');
INSERT INTO UserSkill VALUES(1,101,'Beginner'),(1,103,'Beginner');
INSERT INTO Career VALUES(1,'Data Analyst','Analyze data and help organizations make better decisions.');
INSERT INTO CareerRecommendation VALUES (501,1,1,85.00,'Matches interest in data and existing Python/Excel skills','2026-10-30 10:00:00');
INSERT INTO CareerSkill VALUES (1,101,'Beginner','High'),(1,102,'Beginner','High'),(1,103,'Beginner','High'),(1,104,'Beginner','Medium'),(1,105,'Beginner','High');
INSERT INTO LearningRoadmap VALUES (701,1,'Data Analyst starter roadmap','Learn SQL, Power BI, Statistics, then finish a data analysis project.');
INSERT INTO RoadmapStep VALUES (801,701,102,1,'Learn SQL',12),(802,701,104,2,'Learn Power BI',10),(803,701,105,3,'Practice statistics',10);
INSERT INTO UserRoadmapProgress VALUES(1,801,'Not Started',NULL);
-- Current skill gap: career requirements lacking any matching user skill.
SELECT s.SkillName FROM CareerSkill cs JOIN Skill s ON s.SkillID=cs.SkillID
 LEFT JOIN UserSkill us ON us.SkillID=cs.SkillID AND us.UserID=1
 WHERE cs.CareerID=1 AND us.UserID IS NULL ORDER BY s.SkillID;
-- Example recommendation summary.
SELECT u.Name,c.CareerName,r.MatchScore FROM CareerRecommendation r
 JOIN UserProfile u ON u.UserID=r.UserID JOIN Career c ON c.CareerID=r.CareerID;
