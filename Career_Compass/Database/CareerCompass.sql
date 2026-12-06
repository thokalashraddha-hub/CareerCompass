-- Submission snapshot: original 13-table export plus User 5 records verified in screenshots 21-23.
-- Not a new live export; later demo records are not reconstructed.
-- WARNING: contains DROP TABLE statements. Restore into an empty schema or back up first.
CREATE DATABASE IF NOT EXISTS `shraddhacareercompassdb` CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE `shraddhacareercompassdb`;

-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: shraddhacareercompassdb
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `career`
--

DROP TABLE IF EXISTS `career`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `career` (
  `CareerID` int NOT NULL,
  `CareerName` varchar(100) NOT NULL,
  `CareerDescription` varchar(255) NOT NULL,
  PRIMARY KEY (`CareerID`),
  UNIQUE KEY `CareerName` (`CareerName`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `career`
--

LOCK TABLES `career` WRITE;
/*!40000 ALTER TABLE `career` DISABLE KEYS */;
INSERT INTO `career` VALUES (1,'Data Analyst','Analyze data and help organizations make better decisions.'),(2,'Software Engineer','Design, develop and maintain software applications.'),(3,'AI/ML Engineer','Develop artificial intelligence and machine learning models.'),(4,'Database Developer','Design, develop and manage databases.'),(5,'Cybersecurity Analyst','Protect computer systems and networks from security threats.');
/*!40000 ALTER TABLE `career` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `careerrecommendation`
--

DROP TABLE IF EXISTS `careerrecommendation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `careerrecommendation` (
  `RecommendationID` int NOT NULL AUTO_INCREMENT,
  `UserID` int NOT NULL,
  `CareerID` int NOT NULL,
  `MatchScore` decimal(5,2) DEFAULT NULL,
  `Reason` varchar(255) DEFAULT NULL,
  `CreatedAt` datetime NOT NULL,
  PRIMARY KEY (`RecommendationID`),
  KEY `UserID` (`UserID`),
  KEY `CareerID` (`CareerID`),
  CONSTRAINT `careerrecommendation_ibfk_1` FOREIGN KEY (`UserID`) REFERENCES `userprofile` (`UserID`),
  CONSTRAINT `careerrecommendation_ibfk_2` FOREIGN KEY (`CareerID`) REFERENCES `career` (`CareerID`),
  CONSTRAINT `careerrecommendation_chk_1` CHECK ((`MatchScore` between 0 and 100))
) ENGINE=InnoDB AUTO_INCREMENT=502 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `careerrecommendation`
--

LOCK TABLES `careerrecommendation` WRITE;
/*!40000 ALTER TABLE `careerrecommendation` DISABLE KEYS */;
INSERT INTO `careerrecommendation` VALUES (501,1,1,85.00,'Matches interest in data and existing Python and Excel skills','2026-12-05 00:54:34');
/*!40000 ALTER TABLE `careerrecommendation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `careerskill`
--

DROP TABLE IF EXISTS `careerskill`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `careerskill` (
  `CareerID` int NOT NULL,
  `SkillID` int NOT NULL,
  `RequiredLevel` varchar(20) NOT NULL,
  `Importance` varchar(20) NOT NULL,
  PRIMARY KEY (`CareerID`,`SkillID`),
  KEY `SkillID` (`SkillID`),
  CONSTRAINT `careerskill_ibfk_1` FOREIGN KEY (`CareerID`) REFERENCES `career` (`CareerID`),
  CONSTRAINT `careerskill_ibfk_2` FOREIGN KEY (`SkillID`) REFERENCES `skill` (`SkillID`),
  CONSTRAINT `careerskill_chk_1` CHECK ((`RequiredLevel` in (_utf8mb4'Beginner',_utf8mb4'Intermediate',_utf8mb4'Advanced'))),
  CONSTRAINT `careerskill_chk_2` CHECK ((`Importance` in (_utf8mb4'Low',_utf8mb4'Medium',_utf8mb4'High')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `careerskill`
--

LOCK TABLES `careerskill` WRITE;
/*!40000 ALTER TABLE `careerskill` DISABLE KEYS */;
INSERT INTO `careerskill` VALUES (1,101,'Beginner','High'),(1,102,'Beginner','High'),(1,103,'Beginner','High'),(1,104,'Beginner','Medium'),(1,105,'Beginner','High'),(2,101,'Intermediate','High'),(2,106,'Intermediate','High'),(2,107,'Beginner','Medium'),(2,109,'Intermediate','High'),(3,101,'Intermediate','High'),(3,105,'Intermediate','High'),(3,108,'Intermediate','High'),(4,101,'Beginner','Medium'),(4,102,'Advanced','High'),(5,101,'Beginner','Medium'),(5,110,'Intermediate','High');
/*!40000 ALTER TABLE `careerskill` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `educationlevel`
--

DROP TABLE IF EXISTS `educationlevel`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `educationlevel` (
  `EducationLevelID` int NOT NULL,
  `LevelName` varchar(50) NOT NULL,
  PRIMARY KEY (`EducationLevelID`),
  UNIQUE KEY `LevelName` (`LevelName`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `educationlevel`
--

LOCK TABLES `educationlevel` WRITE;
/*!40000 ALTER TABLE `educationlevel` DISABLE KEYS */;
INSERT INTO `educationlevel` VALUES (3,'Graduate'),(1,'High School'),(2,'Undergraduate');
/*!40000 ALTER TABLE `educationlevel` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `interest`
--

DROP TABLE IF EXISTS `interest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `interest` (
  `InterestID` int NOT NULL,
  `InterestName` varchar(100) NOT NULL,
  PRIMARY KEY (`InterestID`),
  UNIQUE KEY `InterestName` (`InterestName`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `interest`
--

LOCK TABLES `interest` WRITE;
/*!40000 ALTER TABLE `interest` DISABLE KEYS */;
INSERT INTO `interest` VALUES (5,'Cybersecurity'),(1,'Data'),(3,'Design'),(4,'Finance'),(2,'Technology');
/*!40000 ALTER TABLE `interest` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `learningroadmap`
--

DROP TABLE IF EXISTS `learningroadmap`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `learningroadmap` (
  `RoadmapID` int NOT NULL,
  `CareerID` int NOT NULL,
  `Title` varchar(150) NOT NULL,
  `Description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`RoadmapID`),
  KEY `CareerID` (`CareerID`),
  CONSTRAINT `learningroadmap_ibfk_1` FOREIGN KEY (`CareerID`) REFERENCES `career` (`CareerID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `learningroadmap`
--

LOCK TABLES `learningroadmap` WRITE;
/*!40000 ALTER TABLE `learningroadmap` DISABLE KEYS */;
INSERT INTO `learningroadmap` VALUES (701,1,'Data Analyst starter roadmap','Learn SQL, Power BI, Statistics and complete a project.'),(702,2,'Software Engineer roadmap','Learn programming and data structures.'),(703,3,'AI/ML Engineer roadmap','Learn Python, Statistics and Machine Learning.'),(704,4,'Database Developer roadmap','Learn advanced SQL and database development.'),(705,5,'Cybersecurity Analyst roadmap','Learn networking and Python');
/*!40000 ALTER TABLE `learningroadmap` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `major`
--

DROP TABLE IF EXISTS `major`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `major` (
  `MajorID` int NOT NULL,
  `MajorName` varchar(100) NOT NULL,
  PRIMARY KEY (`MajorID`),
  UNIQUE KEY `MajorName` (`MajorName`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `major`
--

LOCK TABLES `major` WRITE;
/*!40000 ALTER TABLE `major` DISABLE KEYS */;
INSERT INTO `major` VALUES (4,'Business'),(1,'Computer Science'),(3,'Engineering'),(2,'Information Technology'),(5,'Mathematics');
/*!40000 ALTER TABLE `major` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roadmapstep`
--

DROP TABLE IF EXISTS `roadmapstep`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roadmapstep` (
  `StepID` int NOT NULL,
  `RoadmapID` int NOT NULL,
  `SkillID` int DEFAULT NULL,
  `StepNumber` int NOT NULL,
  `StepTitle` varchar(150) NOT NULL,
  `EstimatedHours` int DEFAULT NULL,
  PRIMARY KEY (`StepID`),
  UNIQUE KEY `RoadmapID` (`RoadmapID`,`StepNumber`),
  KEY `SkillID` (`SkillID`),
  CONSTRAINT `roadmapstep_ibfk_1` FOREIGN KEY (`RoadmapID`) REFERENCES `learningroadmap` (`RoadmapID`),
  CONSTRAINT `roadmapstep_ibfk_2` FOREIGN KEY (`SkillID`) REFERENCES `skill` (`SkillID`),
  CONSTRAINT `roadmapstep_chk_1` CHECK ((`StepNumber` > 0)),
  CONSTRAINT `roadmapstep_chk_2` CHECK ((`EstimatedHours` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roadmapstep`
--

LOCK TABLES `roadmapstep` WRITE;
/*!40000 ALTER TABLE `roadmapstep` DISABLE KEYS */;
INSERT INTO `roadmapstep` VALUES (801,701,102,1,'Learn SQL',12),(802,701,104,2,'Learn Power BI',10),(803,701,105,3,'Practice Statistics',10),(804,702,101,1,'Learn Python',15),(805,702,106,2,'Learn C++',20),(806,702,107,3,'Learn Java',15),(807,702,109,4,'Learn Data Structures',20),(808,703,101,1,'Learn Python',15),(809,703,105,2,'Learn Statistics',15),(810,703,108,3,'Learn Machine Learning',25),(811,704,102,1,'Learn Advanced SQL',20),(812,704,101,2,'Learn Python',15),(813,705,110,1,'Learn Networking',20),(814,705,101,2,'Learn Python',15);
/*!40000 ALTER TABLE `roadmapstep` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `skill`
--

DROP TABLE IF EXISTS `skill`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `skill` (
  `SkillID` int NOT NULL,
  `SkillName` varchar(100) NOT NULL,
  PRIMARY KEY (`SkillID`),
  UNIQUE KEY `SkillName` (`SkillName`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `skill`
--

LOCK TABLES `skill` WRITE;
/*!40000 ALTER TABLE `skill` DISABLE KEYS */;
INSERT INTO `skill` VALUES (106,'C++'),(109,'Data Structures'),(103,'Excel'),(107,'Java'),(108,'Machine Learning'),(110,'Networking'),(104,'Power BI'),(101,'Python'),(102,'SQL'),(105,'Statistics');
/*!40000 ALTER TABLE `skill` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `userinterest`
--

DROP TABLE IF EXISTS `userinterest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `userinterest` (
  `UserID` int NOT NULL,
  `InterestID` int NOT NULL,
  PRIMARY KEY (`UserID`,`InterestID`),
  KEY `InterestID` (`InterestID`),
  CONSTRAINT `userinterest_ibfk_1` FOREIGN KEY (`UserID`) REFERENCES `userprofile` (`UserID`),
  CONSTRAINT `userinterest_ibfk_2` FOREIGN KEY (`InterestID`) REFERENCES `interest` (`InterestID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `userinterest`
--

LOCK TABLES `userinterest` WRITE;
/*!40000 ALTER TABLE `userinterest` DISABLE KEYS */;
INSERT INTO `userinterest` VALUES (1,1),(2,1),(3,1),(4,1),(1,2),(2,2),(4,2),(5,1),(5,2);
/*!40000 ALTER TABLE `userinterest` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `userprofile`
--

DROP TABLE IF EXISTS `userprofile`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `userprofile` (
  `UserID` int NOT NULL AUTO_INCREMENT,
  `Name` varchar(100) NOT NULL,
  `Age` int DEFAULT NULL,
  `EducationLevelID` int NOT NULL,
  `MajorID` int NOT NULL,
  `StudyTime` int DEFAULT NULL,
  PRIMARY KEY (`UserID`),
  KEY `EducationLevelID` (`EducationLevelID`),
  KEY `MajorID` (`MajorID`),
  CONSTRAINT `userprofile_ibfk_1` FOREIGN KEY (`EducationLevelID`) REFERENCES `educationlevel` (`EducationLevelID`),
  CONSTRAINT `userprofile_ibfk_2` FOREIGN KEY (`MajorID`) REFERENCES `major` (`MajorID`),
  CONSTRAINT `userprofile_chk_1` CHECK ((`Age` between 1 and 120)),
  CONSTRAINT `userprofile_chk_2` CHECK ((`StudyTime` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `userprofile`
--

LOCK TABLES `userprofile` WRITE;
/*!40000 ALTER TABLE `userprofile` DISABLE KEYS */;
INSERT INTO `userprofile` VALUES (1,'Alex',20,2,1,2),(2,'Test Student',21,2,1,3),(3,'Ram',25,3,1,5),(4,'Sarah',21,2,1,3),(5,'Harsha vallika',24,3,1,5);
/*!40000 ALTER TABLE `userprofile` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `userroadmapprogress`
--

DROP TABLE IF EXISTS `userroadmapprogress`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `userroadmapprogress` (
  `UserID` int NOT NULL,
  `StepID` int NOT NULL,
  `Status` varchar(20) NOT NULL,
  `CompletedAt` datetime DEFAULT NULL,
  PRIMARY KEY (`UserID`,`StepID`),
  KEY `StepID` (`StepID`),
  CONSTRAINT `userroadmapprogress_ibfk_1` FOREIGN KEY (`UserID`) REFERENCES `userprofile` (`UserID`),
  CONSTRAINT `userroadmapprogress_ibfk_2` FOREIGN KEY (`StepID`) REFERENCES `roadmapstep` (`StepID`),
  CONSTRAINT `userroadmapprogress_chk_1` CHECK ((`Status` in (_utf8mb4'Not Started',_utf8mb4'In Progress',_utf8mb4'Completed')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `userroadmapprogress`
--

LOCK TABLES `userroadmapprogress` WRITE;
/*!40000 ALTER TABLE `userroadmapprogress` DISABLE KEYS */;
INSERT INTO `userroadmapprogress` VALUES (1,801,'Completed','2026-12-05 23:30:39');
/*!40000 ALTER TABLE `userroadmapprogress` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `userskill`
--

DROP TABLE IF EXISTS `userskill`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `userskill` (
  `UserID` int NOT NULL,
  `SkillID` int NOT NULL,
  `SkillLevel` varchar(20) NOT NULL,
  PRIMARY KEY (`UserID`,`SkillID`),
  KEY `SkillID` (`SkillID`),
  CONSTRAINT `userskill_ibfk_1` FOREIGN KEY (`UserID`) REFERENCES `userprofile` (`UserID`),
  CONSTRAINT `userskill_ibfk_2` FOREIGN KEY (`SkillID`) REFERENCES `skill` (`SkillID`),
  CONSTRAINT `userskill_chk_1` CHECK ((`SkillLevel` in (_utf8mb4'Beginner',_utf8mb4'Intermediate',_utf8mb4'Advanced')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `userskill`
--

LOCK TABLES `userskill` WRITE;
/*!40000 ALTER TABLE `userskill` DISABLE KEYS */;
INSERT INTO `userskill` VALUES (1,101,'Beginner'),(1,103,'Beginner'),(2,101,'Beginner'),(2,102,'Intermediate'),(3,103,'Beginner'),(3,106,'Beginner'),(3,108,'Intermediate'),(3,109,'Beginner'),(4,101,'Beginner'),(4,102,'Beginner'),(5,101,'Beginner'),(5,102,'Beginner');
/*!40000 ALTER TABLE `userskill` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-06  0:06:28
