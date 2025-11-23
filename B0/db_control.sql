CREATE DATABASE db_control;

USE db_control;

CREATE TABLE ctl_job (
    jobID INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    jobName VARCHAR(100),
    description TEXT,
    source VARCHAR(50),
    target VARCHAR(50),
    isActive BOOLEAN
);

CREATE TABLE ctl_config (
    configID INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    jobID INT,
    configName VARCHAR(255),
    configValue TEXT,
    description TEXT,
    sourceURL TEXT,
	sourceType TEXT,
    tableName VARCHAR(100),
    duration VARCHAR(50),
    isActive BOOLEAN,
    lastUpdated TIMESTAMP,
    owner VARCHAR(255),
    FOREIGN KEY (jobID) REFERENCES ctl_job(jobID)
);

CREATE TABLE ctl_run (
    runID INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    jobID INT,
    startTime TIMESTAMP,
    endTime TIMESTAMP NULL,
    status ENUM('RUNNING', 'SUCCESS', 'FAILED'),
    message TEXT,
    FOREIGN KEY (jobID) REFERENCES ctl_job(jobID)
);

CREATE TABLE ctl_table_log (
    tableID INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    runID INT,
    tableName VARCHAR(100),
    rowInserted INT,
    rowUpdated INT,
	rowDeleted INT,
    duration INT,
    FOREIGN KEY (runID) REFERENCES ctl_run(runID)
);

CREATE TABLE ctl_error_log (
    errorID INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    runID INT,
    procedureName ENUM('EXTRACT', 'TRANSFORM', 'LOAD'),
    errorMessage TEXT,
    errorTime TIMESTAMP,
    FOREIGN KEY (runID) REFERENCES ctl_run(runID)
);

