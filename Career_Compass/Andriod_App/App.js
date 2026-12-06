
import React, { useState } from 'react';
import {
  View,
  Text,
  TextInput,
  TouchableOpacity,
  ScrollView,
  StyleSheet,
  Alert,
  ActivityIndicator,
  SafeAreaView,
  StatusBar
} from 'react-native';

const API = 'http://192.168.137.1:5000';

const LEVELS = [
  'Beginner',
  'Intermediate',
  'Advanced'
];

export default function App() {

  const [screen, setScreen] = useState('welcome');
  const [loading, setLoading] = useState(false);

  const [name, setName] = useState('');
  const [age, setAge] = useState('');
  const [studyTime, setStudyTime] = useState('');

  const [education, setEducation] = useState([]);
  const [majors, setMajors] = useState([]);
  const [interests, setInterests] = useState([]);
  const [skills, setSkills] = useState([]);

  const [educationID, setEducationID] = useState(null);
  const [majorID, setMajorID] = useState(null);

  const [selectedInterests, setSelectedInterests] = useState([]);
  const [selectedSkills, setSelectedSkills] = useState({});

  const [userID, setUserID] = useState(null);
  const [profile, setProfile] = useState(null);
  const [recommendations, setRecommendations] = useState([]);
  const [career, setCareer] = useState(null);
  const [skillGap, setSkillGap] = useState([]);
  const [roadmap, setRoadmap] = useState([]);

  // Communicate with Flask API
  async function api(path, method = 'GET', body = null) {

    const options = {
      method: method,
      headers: {
        'Content-Type': 'application/json'
      }
    };

    if (body !== null) {
      options.body = JSON.stringify(body);
    }

    const response = await fetch(API + path, options);
    const data = await response.json();

    if (!response.ok) {
      throw new Error(data.error || 'Request failed');
    }

    return data;
  }

  // Handle loading and connection errors
  async function runTask(task) {
    if (loading) return;

    setLoading(true);

    try {
      await task();
    } catch (error) {
      Alert.alert(
        'Unable to complete request',
        error.message +
        '\n\nCheck your Flask server and hotspot connection.'
      );
    } finally {
      setLoading(false);
    }
  }

  // Load options from MySQL
  function startProfile() {
    runTask(async () => {

      const result = await Promise.all([
        api('/education'),
        api('/majors'),
        api('/interests'),
        api('/skills')
      ]);

      setEducation(result[0]);
      setMajors(result[1]);
      setInterests(result[2]);
      setSkills(result[3]);

      setScreen('profile');
    });
  }

  // Validate student information
  function nextProfile() {

    if (!name.trim() || name.trim().length > 100) {
      Alert.alert('Invalid Name',
        'Enter a name of 1 to 100 characters.');
      return;
    }

    if (!/^\d+$/.test(age) ||
        Number(age) < 1 ||
        Number(age) > 120) {
      Alert.alert('Invalid Age',
        'Enter a valid age between 1 and 120.');
      return;
    }

    if (educationID === null) {
      Alert.alert('Select Education',
        'Please select your education level.');
      return;
    }

    if (majorID === null) {
      Alert.alert('Select Major',
        'Please select your major.');
      return;
    }

    if (!/^\d+$/.test(studyTime) ||
        Number(studyTime) < 0 ||
        Number(studyTime) > 24) {
      Alert.alert('Invalid Study Time',
        'Enter whole study hours between 0 and 24.');
      return;
    }

    setScreen('skills');
  }

  // Select or remove interests
  function toggleInterest(id) {
    setSelectedInterests(previous =>
      previous.includes(id)
        ? previous.filter(item => item !== id)
        : [...previous, id]
    );
  }

  // Select or remove skills
  function toggleSkill(id) {

    setSelectedSkills(previous => {

      const updated = { ...previous };

      if (updated[id]) {
        delete updated[id];
      } else {
        updated[id] = 'Beginner';
      }

      return updated;
    });
  }

  // Change proficiency level
  function changeLevel(id, level) {
    setSelectedSkills(previous => ({
      ...previous,
      [id]: level
    }));
  }

  // Save profile and retrieve recommendations
  function saveProfile() {

    runTask(async () => {

      const body = {
        Name: name.trim(),
        Age: Number(age),
        EducationLevelID: educationID,
        MajorID: majorID,
        StudyTime: Number(studyTime),

        Interests: selectedInterests,

        Skills: Object.entries(selectedSkills).map(
          ([id, level]) => ({
            SkillID: Number(id),
            SkillLevel: level
          })
        )
      };

      const result = await api('/profile', 'POST', body);

      setUserID(result.UserID);
      setScreen('saved');
    });
  }

  // Retrieve profile and recommendations
  async function loadDashboard(id) {

    const result = await Promise.all([
      api('/profile/' + id),
      api('/recommendations/' + id)
    ]);

    setUserID(id);
    setProfile(result[0]);
    setRecommendations(result[1]);
    setScreen('recommendations');
  }

  // Open existing Alex demo profile
  function openDemo() {
    runTask(async () => {
      await loadDashboard(1);
    });
  }

  // Open selected career and retrieve skill gaps
  function openCareer(item) {

    runTask(async () => {

      const data = await api(
        '/skillgap/' + userID + '/' + item.CareerID
      );

      setCareer(item);
      setSkillGap(data);
      setScreen('gap');
    });
  }

  // Retrieve roadmap
  function openRoadmap() {

    runTask(async () => {

      const data = await api(
        '/roadmap/' + userID + '/' + career.CareerID
      );

      setRoadmap(data);
      setScreen('roadmap');
    });
  }

  // Update roadmap step in MySQL
  function updateProgress(stepID, status) {

    runTask(async () => {

      await api('/progress', 'POST', {
        UserID: userID,
        StepID: stepID,
        Status: status
      });

      const updated = await api(
        '/roadmap/' + userID + '/' + career.CareerID
      );

      setRoadmap(updated);
    });
  }

  function button(label, action, secondary = false) {
    return (
      <TouchableOpacity
        disabled={loading}
        style={[
          styles.button,
          secondary && styles.secondaryButton,
          loading && { opacity: 0.6 }
        ]}
        onPress={action}
      >
        <Text style={[
          styles.buttonText,
          secondary && { color: '#2457C5' }
        ]}>
          {label}
        </Text>
      </TouchableOpacity>
    );
  }

  function chip(label, selected, action) {
    return (
      <TouchableOpacity
        key={label}
        style={[
          styles.chip,
          selected && styles.selectedChip
        ]}
        onPress={action}
      >
        <Text style={{
          color: selected ? '#FFFFFF' : '#173B75',
          fontWeight: '600'
        }}>
          {label}
        </Text>
      </TouchableOpacity>
    );
  }

  const totalHours = roadmap.reduce(
    (sum, step) => sum + Number(step.EstimatedHours || 0),
    0
  );

  const completedSteps = roadmap.filter(
    step => step.Status === 'Completed'
  ).length;

  return (

    <SafeAreaView style={styles.safeArea}>

      <StatusBar barStyle="dark-content" />

      <View style={styles.header}>
        <Text style={styles.headerText}>
          🧭 Career Compass
        </Text>
      </View>

      {loading && (
        <ActivityIndicator
          size="large"
          color="#2457C5"
          style={{ margin: 12 }}
        />
      )}

      <ScrollView
        contentContainerStyle={styles.container}
        keyboardShouldPersistTaps="handled"
      >

        {/* WELCOME SCREEN */}

        {screen === 'welcome' && (
          <View style={styles.welcome}>

            <Text style={styles.logo}>🧭</Text>

            <Text style={styles.title}>
              Career Compass
            </Text>

            <Text style={styles.subtitle}>
              Discover Your Career. Build Your Future.
            </Text>

            <Text style={styles.description}>
              Explore career opportunities, identify
              missing skills and build a learning roadmap.
            </Text>

            {button('Get Started', startProfile)}

            {button('Open Demo Profile', openDemo, true)}

            <Text style={styles.footer}>
              Developed by Shraddha Reddy Thokala
            </Text>

          </View>
        )}

        {/* STUDENT PROFILE SCREEN */}

        {screen === 'profile' && (
          <View>

            <Text style={styles.title}>
              Create Your Profile
            </Text>

            <Text style={styles.label}>Full Name</Text>

            <TextInput
              style={styles.input}
              placeholder="Enter your name"
              value={name}
              onChangeText={setName}
              maxLength={100}
            />

            <Text style={styles.label}>Age</Text>

            <TextInput
              style={styles.input}
              placeholder="Enter your age"
              keyboardType="number-pad"
              value={age}
              onChangeText={setAge}
            />

            <Text style={styles.label}>Education Level</Text>

            <View style={styles.chipGroup}>
              {education.map(item =>
                chip(
                  item.LevelName,
                  educationID === item.EducationLevelID,
                  () => setEducationID(item.EducationLevelID)
                )
              )}
            </View>

            <Text style={styles.label}>Major</Text>

            <View style={styles.chipGroup}>
              {majors.map(item =>
                chip(
                  item.MajorName,
                  majorID === item.MajorID,
                  () => setMajorID(item.MajorID)
                )
              )}
            </View>

            <Text style={styles.label}>
              Available Study Hours Per Day
            </Text>

            <TextInput
              style={styles.input}
              placeholder="Example: 2"
              keyboardType="number-pad"
              value={studyTime}
              onChangeText={setStudyTime}
            />

            {button('Next', nextProfile)}

            {button('Back', () => setScreen('welcome'), true)}

          </View>
        )}

        {/* INTERESTS AND SKILLS SCREEN */}

        {screen === 'skills' && (
          <View>

            <Text style={styles.title}>
              Interests & Skills
            </Text>

            <Text style={styles.label}>
              Select Your Interests
            </Text>

            <View style={styles.chipGroup}>
              {interests.map(item =>
                chip(
                  item.InterestName,
                  selectedInterests.includes(item.InterestID),
                  () => toggleInterest(item.InterestID)
                )
              )}
            </View>

            <Text style={styles.label}>
              Select Your Existing Skills
            </Text>

            {skills.map(item => (

              <View key={item.SkillID} style={styles.card}>

                {chip(
                  item.SkillName,
                  Boolean(selectedSkills[item.SkillID]),
                  () => toggleSkill(item.SkillID)
                )}

                {selectedSkills[item.SkillID] && (

                  <View style={styles.chipGroup}>

                    {LEVELS.map(level =>
                      chip(
                        level,
                        selectedSkills[item.SkillID] === level,
                        () => changeLevel(item.SkillID, level)
                      )
                    )}

                  </View>

                )}

              </View>

            ))}

            {button('Save Profile', saveProfile)}

            {button('Back', () => setScreen('profile'), true)}

          </View>
        )}

        {/* PROFILE SAVED SCREEN */}

        {screen === 'saved' && (
          <View>

            <Text style={styles.title}>
              Profile Created Successfully!
            </Text>

            <View style={styles.card}>
              <Text style={styles.cardTitle}>
                Welcome, {name}
              </Text>

              <Text style={styles.body}>
                Your User ID: {userID}
              </Text>

              <Text style={styles.body}>
                Your information has been saved.
              </Text>
            </View>

            {button(
              'Find My Careers',
              () => runTask(() => loadDashboard(userID))
            )}

          </View>
        )}

        {/* RECOMMENDATIONS SCREEN */}

        {screen === 'recommendations' && (
          <View>

            <Text style={styles.title}>
              Recommended Careers
            </Text>

            {profile && (
              <View style={styles.card}>

                <Text style={styles.cardTitle}>
                  Hello, {profile.Name}!
                </Text>

                <Text style={styles.body}>
                  {profile.MajorName}
                </Text>

                <Text style={styles.body}>
                  {profile.LevelName}
                </Text>

                <Text style={styles.body}>
                  Study time: {profile.StudyTime} hours/day
                </Text>

              </View>
            )}

            <Text style={styles.description}>
              Careers ranked by your existing skills
              and proficiency levels.
            </Text>

            {recommendations.map(item => (

              <View key={item.CareerID} style={styles.card}>

                <Text style={styles.cardTitle}>
                  {item.CareerName}
                </Text>

                <Text style={styles.score}>
                  {Number(item.MatchScore).toFixed(0)}% Match
                </Text>

                <View style={styles.progressTrack}>
                  <View style={[
                    styles.progressFill,
                    {
                      width: `${Math.max(
                        0,
                        Math.min(100, Number(item.MatchScore))
                      )}%`
                    }
                  ]} />
                </View>

                <Text style={styles.body}>
                  {item.CareerDescription}
                </Text>

                {button(
                  'View Skill Analysis',
                  () => openCareer(item)
                )}

              </View>

            ))}

            {button('Home', () => setScreen('welcome'), true)}

          </View>
        )}

        {/* SKILL GAP SCREEN */}

        {screen === 'gap' && career && (
          <View>

            <Text style={styles.title}>
              {career.CareerName}
            </Text>

            <Text style={styles.subtitle}>
              Skill Gap Analysis
            </Text>

            {skillGap.map((item, index) => (

              <View key={index} style={styles.card}>

                <Text style={styles.cardTitle}>
                  {item.SkillName}
                </Text>

                <Text style={styles.body}>
                  Required Level: {item.RequiredLevel}
                </Text>

                <Text style={styles.body}>
                  Current Level: {item.CurrentLevel || 'None'}
                </Text>

                <Text style={{
                  fontWeight: 'bold',
                  marginTop: 8,
                  color: item.SkillStatus === 'Completed'
                    ? '#15803D'
                    : '#B45309'
                }}>
                  {item.SkillStatus === 'Completed'
                    ? '✓ Requirement Met'
                    : item.SkillStatus}
                </Text>

              </View>

            ))}

            {button('View Learning Roadmap', openRoadmap)}

            {button(
              'Back',
              () => setScreen('recommendations'),
              true
            )}

          </View>
        )}

        {/* LEARNING ROADMAP SCREEN */}

        {screen === 'roadmap' && career && (
          <View>

            <Text style={styles.title}>
              Learning Roadmap
            </Text>

            <Text style={styles.subtitle}>
              {career.CareerName}
            </Text>

            <View style={styles.card}>

              <Text style={styles.cardTitle}>
                Your Learning Plan
              </Text>

              <Text style={styles.body}>
                Total learning time: {totalHours} hours
              </Text>

              <Text style={styles.body}>
                Estimated study days: {
                  profile && Number(profile.StudyTime) > 0
                    ? Math.ceil(totalHours / profile.StudyTime)
                    : 'Not available'
                }
              </Text>

              <Text style={styles.score}>
                {completedSteps} / {roadmap.length} Completed
              </Text>

              <View style={styles.progressTrack}>
                <View style={[
                  styles.progressFill,
                  {
                    width: `${roadmap.length
                      ? completedSteps / roadmap.length * 100
                      : 0}%`
                  }
                ]} />
              </View>

            </View>

            {roadmap.map(step => (

              <View key={step.StepID} style={styles.card}>

                <Text style={styles.cardTitle}>
                  Step {step.StepNumber}: {step.StepTitle}
                </Text>

                <Text style={styles.body}>
                  Estimated Hours: {step.EstimatedHours}
                </Text>

                <Text style={styles.body}>
                  Status: {step.Status}
                </Text>

                <View style={styles.chipGroup}>

                  {['Not Started', 'In Progress', 'Completed']
                    .map(status =>
                      chip(
                        status,
                        step.Status === status,
                        () => updateProgress(step.StepID, status)
                      )
                    )
                  }

                </View>

              </View>

            ))}

            {button(
              'Back to Skill Analysis',
              () => setScreen('gap'),
              true
            )}

            {button(
              'View Careers',
              () => setScreen('recommendations'),
              true
            )}

          </View>
        )}

      </ScrollView>

    </SafeAreaView>
  );
}

const styles = StyleSheet.create({

  safeArea: {
    flex: 1,
    backgroundColor: '#F0F4FF',
    paddingTop: StatusBar.currentHeight || 0
  },

  header: {
    backgroundColor: '#173B75',
    padding: 18
  },

  headerText: {
    color: '#FFFFFF',
    fontSize: 22,
    fontWeight: 'bold',
    textAlign: 'center'
  },

  container: {
    padding: 20,
    paddingBottom: 40,
    flexGrow: 1
  },

  welcome: {
    flex: 1,
    justifyContent: 'center'
  },

  logo: {
    fontSize: 85,
    textAlign: 'center',
    marginBottom: 15
  },

  title: {
    fontSize: 29,
    fontWeight: 'bold',
    color: '#173B75',
    textAlign: 'center',
    marginBottom: 15
  },

  subtitle: {
    fontSize: 18,
    color: '#526581',
    textAlign: 'center',
    marginBottom: 15
  },

  description: {
    fontSize: 16,
    color: '#536174',
    textAlign: 'center',
    lineHeight: 24,
    marginVertical: 15
  },

  label: {
    fontSize: 16,
    fontWeight: 'bold',
    color: '#173B75',
    marginTop: 16,
    marginBottom: 8
  },

  input: {
    backgroundColor: '#FFFFFF',
    borderWidth: 1,
    borderColor: '#B8C8E3',
    borderRadius: 12,
    padding: 15,
    fontSize: 16,
    color: '#17243C',
    marginBottom: 8
  },

  button: {
    backgroundColor: '#2457C5',
    borderRadius: 12,
    padding: 15,
    marginTop: 14,
    borderWidth: 1,
    borderColor: '#2457C5'
  },

  secondaryButton: {
    backgroundColor: '#FFFFFF'
  },

  buttonText: {
    color: '#FFFFFF',
    fontSize: 16,
    fontWeight: 'bold',
    textAlign: 'center'
  },

  chipGroup: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    marginVertical: 6
  },

  chip: {
    paddingHorizontal: 12,
    paddingVertical: 10,
    borderRadius: 20,
    borderWidth: 1,
    borderColor: '#B8C8E3',
    backgroundColor: '#FFFFFF',
    marginRight: 7,
    marginBottom: 7
  },

  selectedChip: {
    backgroundColor: '#2457C5',
    borderColor: '#2457C5'
  },

  card: {
    backgroundColor: '#FFFFFF',
    borderRadius: 14,
    padding: 17,
    marginVertical: 8,
    elevation: 2
  },

  cardTitle: {
    fontSize: 19,
    fontWeight: 'bold',
    color: '#173B75',
    marginBottom: 8
  },

  body: {
    fontSize: 15,
    color: '#46556B',
    lineHeight: 23,
    marginVertical: 3
  },

  score: {
    fontSize: 23,
    fontWeight: 'bold',
    color: '#2457C5',
    marginVertical: 10
  },

  progressTrack: {
    height: 10,
    backgroundColor: '#DFE7F5',
    borderRadius: 10,
    overflow: 'hidden',
    marginVertical: 8
  },

  progressFill: {
    height: 10,
    backgroundColor: '#2457C5',
    borderRadius: 10
  },

  footer: {
    fontSize: 13,
    color: '#68778D',
    textAlign: 'center',
    marginTop: 30
  }

});
