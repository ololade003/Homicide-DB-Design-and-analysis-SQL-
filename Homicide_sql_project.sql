-- Database creation
Create Database Investigation;

use Investigation;


-- Victims table
create table Victims(
					 victim_id int primary key,
					 full_name varchar(100),
					 age int,
					 occupation varchar(100),
					 dare_of_death datetime,
					 cause_of_death varchar(200)

);

-- Cases table
Create table Cases (
					case_id int primary key,
					victim_id int,
					case_open_date Date,
					case_status varchar(50),
					lead_detective varchar(100),
					FOREIGN KEY (victim_id) REFERENCES Victims(victim_id)
);

-- Suspects Table
Create Table Suspects (
						suspect_id int primary key,
						full_name varchar(100),
						relationship_to_victim varchar(100),
						criminal_history_flag BIT,
						known_motive varchar(100)

);

-- Locations table
CREATE TABLE locations (
                        location_id INT PRIMARY KEY,
						location_name VARCHAR(100),
						location_type VARCHAR(50)
);

-- Events table
Create Table events (
					event_id INT PRIMARY KEY,
					case_id INT,
					event_type VARCHAR(50),
					location_id INT,
					event_datetime DATETIME,
					FOREIGN KEY (case_id) REFERENCES cases(case_id),
					FOREIGN KEY (location_id) REFERENCES locations(location_id)
);

--Event participants table
Create Table event_participants (
								event_id INT,
								suspect_id INT,
								role VARCHAR(50),
								PRIMARY KEY (event_id, suspect_id),
								FOREIGN KEY (event_id) REFERENCES events(event_id),
								FOREIGN KEY (suspect_id) REFERENCES suspects(suspect_id)
);

-- Statements table
Create Table statements (
					      statement_id INT PRIMARY KEY,
						  person_type VARCHAR(20), -- suspect / witness
						  person_id INT,
						  statement_text TEXT,
						  statement_datetime DATETIME
);

-- Alibis table
Create Table alibis (
					  alibi_id INT PRIMARY KEY,
					  suspect_id INT,
					  claimed_location VARCHAR(100),
					  start_time DATETIME,
					  end_time DATETIME,
					  verified_flag BIT,
					  FOREIGN KEY (suspect_id) REFERENCES suspects(suspect_id)
);


--Evidence Table
Create Table evidence (
						  evidence_id INT PRIMARY KEY,
						  case_id INT,
						  evidence_type VARCHAR(50),
						  found_location VARCHAR(100),
						  linked_suspect_id INT NULL,
						  FOREIGN KEY (case_id) REFERENCES cases(case_id),
						  FOREIGN KEY (linked_suspect_id) REFERENCES suspects(suspect_id)
);



--Forensics table
Create Table forensics (
						  forensic_id INT PRIMARY KEY,
						  evidence_id INT,
						  test_type VARCHAR(50),
						  result VARCHAR(100),
						  match_confidence DECIMAL(5,2),
						  FOREIGN KEY (evidence_id) REFERENCES evidence(evidence_id)
);


-- Digital activities table
Create Table digital_activity (
								  record_id INT PRIMARY KEY,
								  suspect_id INT,
								  activity_type VARCHAR(50),
								  activity_datetime DATETIME,
								  location_id INT,
								  FOREIGN KEY (suspect_id) REFERENCES suspects(suspect_id),
								  FOREIGN KEY (location_id) REFERENCES locations(location_id)
);



INSERT INTO victims VALUES
(1, 'Daniel Okorie', 38, 'Real Estate Developer',
 '2025-01-12 22:47:00', 'Blunt force trauma');



INSERT INTO cases VALUES
(101, 1, '2025-01-13', 'Open', 'Detective A. Bello');



INSERT INTO suspects VALUES
(1, 'Marcus Adeyemi', 'Business Partner', 'TRUE', 'Financial dispute'),
(2, 'Lydia Okorie', 'Spouse', 'FALSE', 'Infidelity suspicion'),
(3, 'Tunde Balogun', 'Former Employee', 'TRUE', 'Wrongful termination'),
(4, 'Ibrahim Musa', 'Friend', 'FALSE', 'None known');



INSERT INTO locations VALUES
(1, 'Riverside Walkway', 'crime_scene'),
(2, 'Blue Note Bar', 'bar'),
(3, 'Daniel’s Apartment', 'home'),
(4, 'Ikeja Toll Gate', 'street');



INSERT INTO events VALUES
(201, 101, 'Argument', 2, '2025-01-12 20:15:00'),
(202, 101, 'Meeting', 3, '2025-01-12 21:40:00'),
(203, 101, 'Assault', 1, '2025-01-12 22:40:00');




INSERT INTO event_participants VALUES
(201, 1, 'participant'),
(201, 4, 'witness'),
(202, 2, 'participant'),
(203, 1, 'participant'),
(203, 3, 'participant');



INSERT INTO alibis VALUES
(1, 1, 'Blue Note Bar', '2025-01-12 21:00', '2025-01-12 23:00', 'FALSE'),
(2, 2, 'Daniel’s Apartment', '2025-01-12 21:30', '2025-01-12 23:30', 'TRUE'),
(3, 3, 'Ikeja Toll Gate', '2025-01-12 20:00', '2025-01-12 22:00', 'FALSE'),
(4, 4, 'Home', '2025-01-12 19:00', '2025-01-12 23:00', 'TRUE');



INSERT INTO evidence VALUES
(301, 101, 'Weapon', 'Riverside Walkway', 1),
(302, 101, 'CCTV', 'Riverside Walkway', NULL),
(303, 101, 'Phone Record', 'Telecom Logs', NULL);



INSERT INTO forensics VALUES
(401, 301, 'Fingerprint', 'Match', 97.40),
(402, 301, 'DNA', 'Match', 94.10);



INSERT INTO digital_activity VALUES
(501, 1, 'GPS', '2025-01-12 22:35:00', 1),
(502, 3, 'Call', '2025-01-12 22:20:00', 4),
(503, 2, 'GPS', '2025-01-12 22:45:00', 3);



-- To perform EDA

-- Who is the victim
SELECT * 
FROM Victims;


-- Who are the suspects
select *
from Suspects;


-- What events occured
select * 
from events;




--INVESTIGATIONS CHALLENGES


--1. Who is the victim, when did they die, what is the cause of death,
--    status of the case and the lead detective on the case.

select v.full_name,
	   v.date_of_death,
	   v.age,
	   v.cause_of_death,
	   c.case_status,
	   c.lead_detective
from Victims v
join Cases c on v.victim_id = c.victim_id;





-- 2. Who are the suspects and what are their motives

select suspect_id,
       full_name,
	   relationship_to_victim,
	   criminal_history_flag,
	   known_motive
from Suspects;





--3. Which of the suspects were involved in events close to the night of the murder


select s.full_name,
	   e.event_type,
	   e.event_datetime,
	   l.location_name,
	   ep.role
from events e
join event_participants ep on e.event_id = ep.event_id
join suspects s on ep.suspect_id = s.suspect_id 
join locations l on e.location_id = l.location_id
where CAST(e.event_datetime as date) = '2025-01-12'
order by e.event_datetime;






--4. What events occured within 30 minutes of the victim's death and where did it occur

select e.event_type,
	   e.event_datetime,
	   l.location_name
from events e
join locations l on e.location_id = l.location_id 
where e.event_datetime between '2025-01-12 22:15:00' and '2025-01-12 22:47:00';








--5. What alibis did supects claim during the murder window

select s.full_name,
	   a.claimed_location,
	   a.start_time,
	   a.end_time,
	   a.verified_flag
from alibis a
join suspects s on a.suspect_id = s.suspect_id;






--6. Which suspects' digital activity contradicts their alibi


select s.full_name,
	   a.claimed_location,
	   l.location_name as Actual_location,
	   d.activity_datetime
from alibis a 
join digital_activity d on a.suspect_id = d.suspect_id
join locations l on d.location_id = l.location_id
join Suspects s on s.suspect_id = a.suspect_id
where d.activity_datetime between a.start_time and a.end_time
      AND a.claimed_location <> l.location_name;






--7. Which suspects were digitally present at the crime scene near time of death


select distinct s.full_name,
				d.activity_datetime 
from digital_activity d
join suspects s on d.suspect_id = s.suspect_id
join locations l on d.location_id = l.location_id
where l.location_type = 'crime_scene' 
AND d.activity_datetime between '2025-01-12 22:15:00' and '2025-01-12 22:45:00';





--8. Does any physical evidence tie directly to a suspect

select s.full_name,
	   e.evidence_type,
	   f.test_type,
	   f.match_confidence 
from forensics f
join evidence e on f.evidence_id = e.evidence_id 
join Suspects s on e.linked_suspect_id = s.suspect_id;







--9. Combine motive, opportunity, and means

WITH suspect_profile as (
           select s.suspect_id,
				  s.full_name,
				  s.known_motive,
				  count(distinct ep.event_id) as event_count,
				  count(distinct d.record_id) as digital_presence
		   from Suspects s 
		   left join event_participants ep on s.suspect_id = ep.suspect_id
		   left join digital_activity d on s.suspect_id = d.suspect_id
		   group by s.suspect_id, s.full_name, s.known_motive

)
select *
from suspect_profile
order by digital_presence desc;




















