DROP DATABASE IF EXISTS hogwarts_unlocked;

CREATE DATABASE hogwarts_unlocked;
USE hogwarts_unlocked

CREATE TABLE houses (
    house_id INT AUTO_INCREMENT PRIMARY KEY,
    house_name VARCHAR(50) NOT NULL UNIQUE,
    founder VARCHAR(100),
    house_ghost VARCHAR(100),
    common_room_location VARCHAR(100)
);

CREATE TABLE wands (
    wand_id INT AUTO_INCREMENT PRIMARY KEY,
    wood VARCHAR(50),
    core VARCHAR(50),
    length_inches DECIMAL(4,2)
);    

CREATE TABLE characters (
    character_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    house_id INT,
    role VARCHAR(50),
    blood_status VARCHAR(50),
    wand_id INT, -- MODIFIED: Replaced 'wand_details' with a foreign key.
    birth_year INT,
    death_year INT,
    FOREIGN KEY (house_id) REFERENCES houses(house_id),
    FOREIGN KEY (wand_id) REFERENCES wands(wand_id) -- MODIFIED: Added foreign key constraint.
);

CREATE TABLE character_relationships (
    character1_id INT,
    character2_id INT,
    relationship_type VARCHAR(50), -- e.g., 'Friend', 'Rival', 'Family', 'Mentor'
    PRIMARY KEY (character1_id, character2_id),
    FOREIGN KEY (character1_id) REFERENCES characters(character_id),
    FOREIGN KEY (character2_id) REFERENCES characters(character_id)
);

CREATE TABLE spells (
    spell_id INT AUTO_INCREMENT PRIMARY KEY,
    spell_name VARCHAR(100) NOT NULL UNIQUE,
    type VARCHAR(50), -- charm, hex, curse
    effect TEXT,
    light_color VARCHAR(30)
);

CREATE TABLE locations (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    type VARCHAR(50), -- room, magical place, etc.
    description TEXT
);

CREATE TABLE events (
    event_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    event_type VARCHAR(50),
    event_date DATE,
    location_id INT,

    FOREIGN KEY (location_id) REFERENCES locations(location_id)
);

CREATE TABLE event_participation (
    event_id INT,
    character_id INT,
    role_in_event VARCHAR(50),

    PRIMARY KEY (event_id, character_id),
    FOREIGN KEY (event_id) REFERENCES events(event_id),
    FOREIGN KEY (character_id) REFERENCES characters(character_id)
);

CREATE TABLE spell_usage (
    spell_id INT,
    character_id INT,
    event_id INT,
    usage_count INT DEFAULT 1,

    PRIMARY KEY (spell_id, character_id, event_id),
    FOREIGN KEY (spell_id) REFERENCES spells(spell_id),
    FOREIGN KEY (character_id) REFERENCES characters(character_id),
    FOREIGN KEY (event_id) REFERENCES events(event_id)
);

USE hogwarts_unlocked;


INSERT INTO houses (house_name, founder, house_ghost, common_room_location) VALUES
('Gryffindor', 'Godric Gryffindor', 'Nearly Headless Nick', 'Gryffindor Tower'),
('Slytherin', 'Salazar Slytherin', 'The Bloody Baron', 'Dungeons'),
('Ravenclaw', 'Rowena Ravenclaw', 'The Grey Lady', 'Ravenclaw Tower'),
('Hufflepuff', 'Helga Hufflepuff', 'The Fat Friar', 'Near the kitchens');

INSERT INTO wands (wand_id, wood, core, length_inches) VALUES
(1, 'Holly', 'Phoenix feather', 11.00),        -- Harry Potter
(2, 'Vine', 'Dragon heartstring', 10.75),    -- Hermione Granger
(3, 'Willow', 'Unicorn hair', 14.00),        -- Ron Weasley
(4, 'Cherry', 'Unicorn hair', 13.00),        -- Neville Longbottom
(5, 'Yew', 'Unicorn hair', 11.00),           -- Ginny Weasley
(6, 'Elder', 'Thestral tail hair', 15.00),   -- Albus Dumbledore
(7, 'Fir', 'Dragon heartstring', 9.50),      -- Minerva McGonagall
(8, 'Hawthorn', 'Unicorn hair', 10.00),      -- Draco Malfoy
(9, 'Yew', 'Phoenix feather', 13.50),        -- Tom Riddle (Voldemort)
(10, 'Walnut', 'Dragon heartstring', 12.75), -- Bellatrix Lestrange
(11, 'Elm', 'Dragon heartstring', NULL),     -- Lucius Malfoy (length unknown)
(12, 'Birch', 'Dragon heartstring', 8.00),   -- Dolores Umbridge
(13, 'Ash', 'Unicorn hair', 12.25),          -- Cedric Diggory
(14, 'Walnut', 'Dragon heartstring', 10.75), -- Sirius Black (same as Bellatrix's)
(15, 'Cypress', 'Unicorn hair', 10.25),      -- Remus Lupin
(16, 'Chestnut', 'Dragon heartstring', 9.25),-- Peter Pettigrew
(17, 'Willow', 'Unknown core', 10.25),       -- Lily Potter
(18, 'Mahogany', 'Unknown core', 11.00);      -- James Potter

INSERT INTO wands (wand_id, wood, core, length_inches) VALUES
(19, 'Oak', 'Unknown', 16.00),         -- Rubeus Hagrid
(20, 'Cedar', 'Dragon heartstring', 10.25), -- Horace Slughorn
(21, 'Rosewood', 'Veela hair', 9.50),   -- Fleur Delacour
(22, 'Hornbeam', 'Dragon heartstring', 10.25); -- Viktor Krum

USE hogwarts_unlocked;

-- Expanded Characters List
INSERT INTO characters (character_id, full_name, house_id, role, blood_status, wand_id, birth_year, death_year) VALUES
-- Main Gryffindors
(1, 'Harry Potter', 1, 'Student', 'Half-blood', 1, 1980, NULL),
(2, 'Hermione Granger', 1, 'Student', 'Muggle-born', 2, 1979, NULL),
(3, 'Ron Weasley', 1, 'Student', 'Pure-blood', 3, 1980, NULL),
(4, 'Neville Longbottom', 1, 'Student', 'Pure-blood', 4, 1980, NULL),
(5, 'Ginny Weasley', 1, 'Student', 'Pure-blood', 5, 1981, NULL),
(6, 'Albus Dumbledore', 1, 'Headmaster', 'Half-blood', 6, 1881, 1997),
(7, 'Minerva McGonagall', 1, 'Professor', 'Half-blood', 7, 1935, NULL),
(8, 'Draco Malfoy', 2, 'Student', 'Pure-blood', 8, 1980, NULL),
(9, 'Severus Snape', 2, 'Professor', 'Half-blood', NULL, 1960, 1998),
(10, 'Tom Riddle (Voldemort)', 2, 'Dark Lord', 'Half-blood', 9, 1926, 1998),
(11, 'Bellatrix Lestrange', 2, 'Death Eater', 'Pure-blood', 10, 1951, 1998),
(12, 'Lucius Malfoy', 2, 'Death Eater', 'Pure-blood', 11, 1954, NULL),
(13, 'Dolores Umbridge', 2, 'Professor', 'Half-blood', 12, 1965, NULL),
(14, 'Luna Lovegood', 3, 'Student', 'Pure-blood', NULL, 1981, NULL),
(15, 'Cho Chang', 3, 'Student', 'Unknown', NULL, 1979, NULL),
(16, 'Filius Flitwick', 3, 'Professor', 'Half-goblin', NULL, 1958, NULL),
(17, 'Garrick Ollivander', 3, 'Wandmaker', 'Pure-blood', NULL, 1909, NULL),
(18, 'Cedric Diggory', 4, 'Student', 'Pure-blood', 13, 1977, 1995),
(19, 'Nymphadora Tonks', 4, 'Auror', 'Half-blood', NULL, 1973, 1998),
(20, 'Pomona Sprout', 4, 'Professor', 'Unknown', NULL, 1941, NULL),
(21, 'Sirius Black', 1, 'Order of the Phoenix', 'Pure-blood', 14, 1959, 1996),
(22, 'Remus Lupin', 1, 'Professor', 'Half-blood', 15, 1960, 1998),
(23, 'Peter Pettigrew', 1, 'Death Eater', 'Half-blood', 16, 1960, 1998),
(24, 'Fred Weasley', 1, 'Student', 'Pure-blood', NULL, 1978, 1998),
(25, 'George Weasley', 1, 'Student', 'Pure-blood', NULL, 1978, NULL),
(26, 'Lily Potter', 1, 'Order of the Phoenix', 'Muggle-born', 17, 1960, 1981),
(27, 'James Potter', 1, 'Order of the Phoenix', 'Pure-blood', 18, 1960, 1981),
(28, 'Molly Weasley', 1, 'Order of the Phoenix', 'Pure-blood', NULL, 1949, NULL),
(29, 'Arthur Weasley', 1, 'Ministry of Magic', 'Pure-blood', NULL, 1950, NULL),
(30, 'Percy Weasley', 1, 'Ministry Official', 'Pure-blood', NULL, 1976, NULL),
(31, 'Bill Weasley', 1, 'Curse-Breaker', 'Pure-blood', NULL, 1970, NULL),
(32, 'Charlie Weasley', 1, 'Dragonologist', 'Pure-blood', NULL, 1972, NULL),
(33, 'Rubeus Hagrid', 1, 'Groundskeeper', 'Half-giant', 19, 1928, NULL),
(34, 'Sybill Trelawney', 3, 'Professor', 'Half-blood', NULL, 1960, NULL),
(35, 'Horace Slughorn', 2, 'Professor', 'Pure-blood', 20, 1881, NULL),
(36, 'Argus Filch', NULL, 'Caretaker', 'Squib', NULL, 1951, NULL),
(37, 'Narcissa Malfoy', 2, 'Socialite', 'Pure-blood', NULL, 1955, NULL),
(38, 'Andromeda Tonks', 2, 'Outcast', 'Pure-blood', NULL, 1953, NULL),
(39, 'Ted Tonks', NULL, 'Healer', 'Muggle-born', NULL, 1953, 1998),
(40, 'Dean Thomas', 1, 'Student', 'Half-blood', NULL, 1980, NULL),
(41, 'Seamus Finnigan', 1, 'Student', 'Half-blood', NULL, 1980, NULL),
(42, 'Parvati Patil', 1, 'Student', 'Pure-blood', NULL, 1980, NULL),
(43, 'Padma Patil', 3, 'Student', 'Pure-blood', NULL, 1980, NULL),
(44, 'Lavender Brown', 1, 'Student', 'Pure-blood', NULL, 1979, 1998),
(45, 'Alastor "Mad-Eye" Moody', NULL, 'Auror', 'Pure-blood', NULL, 1940, 1997),
(46, 'Kingsley Shacklebolt', NULL, 'Auror', 'Pure-blood', NULL, 1960, NULL),
(47, 'Cornelius Fudge', NULL, 'Minister for Magic', 'Pure-blood', NULL, 1950, NULL),
(48, 'Rita Skeeter', NULL, 'Journalist', 'Half-blood', NULL, 1951, NULL),
(49, 'Dobby', NULL, 'House-elf', 'House-elf', NULL, NULL, 1998),
(50, 'Kreacher', NULL, 'House-elf', 'House-elf', NULL, NULL, NULL),
(51, 'Griphook', NULL, 'Goblin', 'Goblin', NULL, NULL, 1998),
(52, 'Vincent Crabbe', 2, 'Student', 'Pure-blood', NULL, 1980, 1998),
(53, 'Gregory Goyle', 2, 'Student', 'Pure-blood', NULL, 1980, NULL),
(54, 'Pansy Parkinson', 2, 'Student', 'Pure-blood', NULL, 1980, NULL),
(55, 'Fleur Delacour', NULL, 'Student', 'Quarter-veela', 21, 1977, NULL),
(56, 'Viktor Krum', NULL, 'Student', 'Human', 22, 1976, NULL),
(57, 'Xenophilius Lovegood', 3, 'Editor', 'Pure-blood', NULL, 1950, NULL),
(58, 'Aberforth Dumbledore', 1, 'Barman', 'Half-blood', NULL, 1884, NULL),
(59, 'Gellert Grindelwald', NULL, 'Dark Lord', 'Pure-blood', NULL, 1883, 1998);

-- Expanded Character Relationships Web

-- Friendships & Alliances (The Golden Trio & Dumbledore's Army)
INSERT INTO character_relationships (character1_id, character2_id, relationship_type) VALUES
(1, 2, 'Friend'), (1, 3, 'Friend'), (2, 3, 'Friend'),
(1, 4, 'Friend'), (1, 5, 'Married'), (2, 5, 'Friend'), (3, 4, 'Friend'),
(1, 14, 'Friend'), (4, 14, 'Friend'), (5, 14, 'Friend'),
(1, 40, 'Friend'), (1, 41, 'Friend'), (3, 40, 'Friend'), (3, 41, 'Friend'),
(40, 41, 'Friend');

-- Romantic Relationships
INSERT INTO character_relationships (character1_id, character2_id, relationship_type) VALUES
(22, 19, 'Married'), (31, 55, 'Married'),
(28, 29, 'Married'), (26, 27, 'Married'), (12, 37, 'Married'), (38, 39, 'Married'),
(3, 44, 'Romantic Interest'), (1, 15, 'Romantic Interest'), (2, 56, 'Romantic Interest');
INSERT INTO character_relationships (character1_id, character2_id, relationship_type) VALUES
(28, 3, 'Family (Mother/Son)'), (29, 3, 'Family (Father/Son)'),
(28, 5, 'Family (Mother/Daughter)'), (29, 5, 'Family (Father/Daughter)'),
(3, 5, 'Sibling'), (3, 24, 'Sibling'), (3, 25, 'Sibling'), (3, 30, 'Sibling'),
(3, 31, 'Sibling'), (3, 32, 'Sibling'), (24, 25, 'Sibling');

-- Family: The Potters & Marauders
INSERT INTO character_relationships (character1_id, character2_id, relationship_type) VALUES
(1, 26, 'Family (Son)'), (1, 27, 'Family (Son)'),
(1, 21, 'Godfather'),
(21, 22, 'Friend'), (21, 27, 'Friend'), (22, 27, 'Friend'), (23, 27, 'Friend');

-- Family: The Malfoys & Blacks
INSERT INTO character_relationships (character1_id, character2_id, relationship_type) VALUES
(8, 12, 'Family (Son)'), (8, 37, 'Family (Son)'),
(11, 37, 'Sibling'), (11, 38, 'Sibling'), (37, 38, 'Sibling'),
(11, 21, 'Family (Cousin)'), (37, 21, 'Family (Cousin)'), (38, 21, 'Family (Cousin)'),
(19, 38, 'Family (Daughter)'), (19, 39, 'Family (Daughter)');

-- Family: The Dumbledores & Others
INSERT INTO character_relationships (character1_id, character2_id, relationship_type) VALUES
(6, 58, 'Sibling'), (14, 57, 'Family (Daughter)'), (42, 43, 'Sibling');

-- Rivalry & Enmity
INSERT INTO character_relationships (character1_id, character2_id, relationship_type) VALUES
(1, 10, 'Enemy'), (6, 10, 'Enemy'), (1, 8, 'Rival'),
(9, 21, 'Rival'), (9, 27, 'Rival'), (9, 22, 'Rival'),
(6, 59, 'Enemy'), (52, 1, 'Rival'), (53, 1, 'Rival');

-- Allegiance & Mentorship (Order vs. Death Eaters)
INSERT INTO character_relationships (character1_id, character2_id, relationship_type) VALUES
(11, 10, 'Follower (Death Eater)'), (12, 10, 'Follower (Death Eater)'),
(9, 10, 'Follower (Death Eater)'), (23, 10, 'Follower (Death Eater)'),
(8, 52, 'Associate'), (8, 53, 'Associate'),
(9, 6, 'Allegiance (Order)'), (21, 6, 'Allegiance (Order)'),
(22, 6, 'Allegiance (Order)'), (45, 6, 'Allegiance (Order)'),
(7, 6, 'Allegiance (Order)'), (46, 6, 'Allegiance (Order)'),
(1, 6, 'Mentor'), (1, 22, 'Mentor'), (19, 45, 'Mentor');

-- Master/Servant Relationships
INSERT INTO character_relationships (character1_id, character2_id, relationship_type) VALUES
(49, 1, 'Loyalty (House-elf)'), (50, 21, 'Servant (House-elf)'), (50, 1, 'Servant (House-elf)');

INSERT INTO spells (spell_name, type, effect, light_color) VALUES
('Accio', 'Charm', 'Summons objects toward the caster', 'None'),
('Alohomora', 'Charm', 'Opens locked objects', 'Blue'),
('Avada Kedavra', 'Curse', 'Kills opponent instantly', 'Green'),
('Crucio', 'Curse', 'Inflicts intense, excruciating pain', 'Red'),
('Imperio', 'Curse', 'Controls another person’s actions', 'White'),
('Expelliarmus', 'Charm', 'Disarms your opponent', 'Red'),
('Stupefy', 'Charm', 'Stuns opponent', 'Red'),
('Protego', 'Charm', 'Shields caster from spells', 'Blue'),
('Expecto Patronum', 'Charm', 'Summons a Patronus to ward off Dementors', 'Silver'),
('Lumos', 'Charm', 'Creates light at wand tip', 'White'),
('Nox', 'Charm', 'Extinguishes wand light', 'None'),
('Petrificus Totalus', 'Charm', 'Binds body in a full Body-Bind', 'Blue'),
('Wingardium Leviosa', 'Charm', 'Levitates objects', 'Silver'),
('Sectumsempra', 'Curse', 'Causes deep cuts and bleeding', 'White'),
('Reducto', 'Charm', 'Blasts solid objects into pieces', 'Blue'),
('Obliviate', 'Charm', 'Erases target’s memories', 'White'),
('Rictusempra', 'Charm', 'Tickling spell', 'Silver'),
('Expulso', 'Charm', 'Creates an explosion at the target site', 'Blue'),
('Incendio', 'Charm', 'Produces fire', 'Orange'),
('Aparecium', 'Charm', 'Reveals invisible ink', 'None'),
('Muffliato', 'Charm', 'Fills ears with buzzing to avoid eavesdropping', 'None'),
('Reparo', 'Charm', 'Repairs broken objects', 'Blue'),
('Rennervate', 'Charm', 'Revives someone unconscious', 'Green'),
('Silencio', 'Charm', 'Silences the target', 'Blue'),
('Tarantallegra', 'Jinx', 'Forces opponent to dance uncontrollably', 'Red'),
('Impedimenta', 'Charm', 'Slows or stops a target', 'Blue'),
('Bombarda', 'Charm', 'Causes a small explosion', 'Orange'),
('Confringo', 'Curse', 'Explodes target violently', 'Orange'),
('Diffindo', 'Charm', 'Cuts objects', 'White'),
('Engorgio', 'Charm', 'Enlarges objects or beings', 'Blue');

USE hogwarts_unlocked;
INSERT INTO locations (name, type, description) VALUES
('Great Hall', 'Room', 'The main dining and meeting hall of Hogwarts.'),
('Room of Requirement', 'Room', 'A magical room that appears when needed.'),
('Gryffindor Common Room', 'Room', 'Living area for Gryffindor students.'),
('Slytherin Common Room', 'Room', 'Living area for Slytherin students.'),
('Ravenclaw Common Room', 'Room', 'Living area for Ravenclaw students.'),
('Hufflepuff Common Room', 'Room', 'Living area for Hufflepuff students.'),
('Dumbledore’s Office', 'Room', 'Office of the Headmaster of Hogwarts.'),
('Hagrid’s Hut', 'School Area', 'Home of Rubeus Hagrid on the school grounds.'),
('The Library', 'Room', 'Hogwarts library filled with magical books.'),
('The Astronomy Tower', 'Room', 'The tallest tower at Hogwarts, used for Astronomy classes.'),
('The Forbidden Forest', 'Magical Place', 'Dark forest on the edge of the Hogwarts grounds.'),
('The Black Lake', 'Magical Place', 'Large lake near Hogwarts, home to merpeople and a giant squid.'),
('The Whomping Willow', 'Magical Place', 'Violent tree hiding a secret passage to the Shrieking Shack.'),
('The Shrieking Shack', 'Magical Place', 'Abandoned house near Hogsmeade, known to be haunted.'),
('The Quidditch Pitch', 'School Area', 'Field where Quidditch matches are held.'),
('Diagon Alley', 'Magical Place', 'Wizard shopping district in London.'),
('Hogsmeade Village', 'Magical Place', 'Only all-wizard village in Britain, near Hogwarts.'),
('Hogwarts Express', 'Magical Place', 'Train that transports students to Hogwarts.'),
('Ministry of Magic', 'Magical Place', 'Governing body of the magical community.'),
('Grimmauld Place', 'Magical Place', 'Ancestral home of the Black family, used by the Order of the Phoenix.'),
('Chamber of Secrets', 'Room', 'Hidden chamber created by Salazar Slytherin.'),
('The Burrow', 'Magical Place', 'Home of the Weasley family.'),
('Godric’s Hollow', 'Magical Place', 'Birthplace of Harry and site of his parents’ death.'),
('The Leaky Cauldron', 'Magical Place', 'Pub and entrance to Diagon Alley.'),
('Azkaban Prison', 'Magical Place', 'Island prison for dangerous wizards.');

USE hogwarts_unlocked;
INSERT INTO events (name, event_type, event_date, location_id) VALUES
('Sorting Ceremony - Year 1', 'Ceremony', '1991-09-01', 1), -- Great Hall
('DA Meeting', 'Meeting', '1995-10-15', 2), -- Room of Requirement
('Yule Ball', 'Social', '1994-12-25', 1), -- Great Hall
('Quidditch Final - Gryffindor vs Slytherin', 'Match', '1993-05-20', 15), -- Quidditch Pitch
('Triwizard First Task', 'Tournament', '1994-11-24', 11), -- Forbidden Forest
('Battle at Department of Mysteries', 'Battle', '1996-06-18', 19), -- Ministry of Magic
('Dumbledore’s Death', 'Death', '1997-06-30', 10), -- Astronomy Tower
('Slughorn’s Christmas Party', 'Social', '1996-12-20', 1), -- Great Hall
('Rescue of Sirius', 'Rescue', '1994-06-06', 14), -- The Shrieking Shack
('Dobby’s Death', 'Death', '1998-03-01', 12), -- Black Lake
('Battle of Hogwarts', 'Battle', '1998-05-02', 1), -- Great Hall
('Harry visits Godric’s Hollow', 'Visit', '1997-12-24', 23), -- Godric’s Hollow
('Escape from Gringotts', 'Break-in', '1998-04-01', 16), -- Diagon Alley
('Arrival of Dementors on Train', 'Attack', '1993-09-01', 18), -- Hogwarts Express
('Riddle opens Chamber of Secrets', 'Dark Event', '1943-06-01', 21); -- Chamber of Secrets

INSERT INTO events (name, event_type, event_date, location_id) VALUES
('Troll in the Dungeon', 'Attack', '1991-10-31', 1), -- Great Hall
('Norbert Hatches', 'Creature Incident', '1992-04-01', 8), -- Hagrid’s Hut
('Dobby’s Warning', 'Visit', '1992-07-31', 22), -- The Burrow (used for Privet Drive substitute)
('Flying Car Arrival', 'Arrival', '1992-09-01', 1), -- Great Hall
('Hermione Petrified', 'Dark Event', '1993-03-01', 9), -- Library
('Your a wizard harry', 'Visit', '1991-09-01', 22), -- The Burrow (used for Privet Drive substitute)
('Buckbeak’s Rescue', 'Rescue', '1994-06-06', 11), -- Forbidden Forest
('Snape Exposes Lupin', 'Revelation', '1994-06-03', 14), -- Shrieking Shack
('Second Task - Lake Rescue', 'Tournament', '1995-02-24', 12), -- Black Lake
('Third Task & Portkey', 'Tournament', '1995-06-24', 15), -- Quidditch Pitch
('Voldemort Returns', 'Dark Ritual', '1995-06-24', 25), -- Cemetery proxy via Azkaban (location_id)
('O.W.L. Exams & Fireworks', 'Disruption', '1996-06-15', 1), -- Great Hall
('Sirius Black’s Death', 'Death', '1996-06-18', 19), -- Ministry of Magic
('Sectumsempra Duel', 'Duel', '1997-03-01', 9), -- Bathroom
('Horcrux Cave Retrieval', 'Mission', '1997-06-25', 25), -- Proxy location: Azkaban (used for island)
('Snape’s Memories Revealed', 'Revelation', '1998-05-02', 14), -- Astronomy Tower
('Final Duel: Harry vs. Voldemort', 'Duel', '1998-05-02', 1); -- Great Hall

USE hogwarts_unlocked;
INSERT INTO event_participation (event_id, character_id, role_in_event) VALUES
(1, 1, 'Sorted'), -- Harry sorted
(1, 2, 'Sorted'), -- Hermione sorted
(1, 3, 'Sorted'), -- Ron sorted
(16, 1, 'Witness'), -- Troll
(16, 2, 'Participant'), -- Troll
(16, 3, 'Participant'), -- troll
(10, 1, 'Witness'), -- harry in dobbys death
(32, 4, 'Killer'), -- neville kills nagini
(21, 1, 'Visited'), -- You're a wizard harry
(4, 1, 'Fighter'), -- Final chambers
(20, 10, 'Attacker'), -- Petrifies hermione 
(20, 2, 'Attacked'), -- hermione petrified
(18, 1, 'Warned'), -- Dobby's visit
(22, 1, 'Rescuer'), -- saves buckbeak
(22, 2, 'Rescuer'), -- saves buckbeak
(19, 3, 'Arrived'), -- Ron flying car
(19, 1, 'Arrived'), -- Harry flying car
(14, 1, 'Target'), -- Dementor train
(14, 2, 'Passenger'), -- dementor train 
(14, 3, 'Passenger'),-- dementor train
(14, 22, 'Rescues'), -- Lupin saves harry from dementors
(15, 3, 'rescuer'), -- Chamber of secrets ron
(15, 1, 'Rescuer'), -- harry rescues ginny
(15, 5, 'Rescued'), -- ginny rescued
(23, 9, 'Exposes Lupin'), -- Snape exposes lupin
(9, 21, 'Rescued'), -- Sirius
(9, 2, 'Rescuer'), -- Hermione rescues sirius
(9, 1, 'Rescuer'), -- Harry rescues sirius
(5, 18, 'Champion'), -- cedric wins first Task
(5, 1, 'Champion'), -- harry wins first Task
(24, 1, 'Champion'), -- Second Task Harry
(24, 18, 'Champion'), -- Second Task cedric
(24, 15, 'Hostage'), -- Cho
(24, 5, 'Hostage'), -- Ginny
(25, 1, 'Participant'), -- Maze + Graveyard
(25, 18, 'Participant'), -- Cedric
(26, 12, 'Witness'), -- Lucius
(26, 23, 'Performer'), -- peter calls dark lord
(2, 1, 'Founder'), -- DA formed
(2, 2, 'Member'), -- DA
(2, 3, 'Member'), -- DA
(2, 5, 'Member'), -- DA
(2, 14, 'Member'), -- Luna DA
(27, 1, 'Exam-taker'), -- OWLs
(27, 2, 'Exam-taker'), -- OWLs
(27, 3, 'Exam-taker'), -- OWLs
(27, 4, 'Exam-taker'), -- OWLs
(27, 13, 'Prank target'), -- Umbridge in twins pranks 
(27, 24, 'Prankster'), -- Fred
(27, 25, 'Prankster'), -- George
(6, 1, 'Fighter'), -- harry Ministry Battle
(6, 2, 'Fighter'), -- hermione Ministry Battle
(6, 3, 'Fighter'), -- Ron Ministry Battle
(6, 4, 'Fighter'), -- Neville Ministry Battle
(6, 5, 'Fighter'), -- Ginny Ministry Battle
(6, 14, 'Fighter'),-- Luna Ministry Battle
(6, 21, 'Killed'), -- Sirius dies Ministry Battle
(6, 11, 'Killer'), -- Bellatrix Ministry Battle
(29, 1, 'Duelist'), -- Sectumsempra
(29, 8, 'Duelist'), -- Draco
(8, 14 , 'Attendee'), -- luna attends Slughorn’s Party
(8, 1, 'Attendee'), -- harry attends party
(8, 3, 'Attendee'), -- hermione attends party
(7, 6, 'Killed'), -- Dumbledore's Death
(7, 8, 'Attacker'), -- Draco disarms Dumbledore
(7, 9, 'Killer'), -- Snape kills dumbledore
(7, 1, 'Witness'), -- harry in dumbledore's death
(26, 10, 'Killer'), -- Voldemort returns
(26, 18, 'Killed'), -- Cedric dies
(12, 1, 'Visitor'), -- Godric’s Hollow
(12, 2, 'Companion'), -- Hermione with harry in godric's hollow
(13, 1, 'Robber'), -- Gringotts escape Harry
(13, 2, 'Robber'),-- Gringotts escape Hermione
(13, 3, 'Robber'),-- Gringotts escape Ron
(11, 1, 'Fighter'), -- Harry in Battle of hogwarts
(11, 2, 'Fighter'), -- Hermione in Battle of hogwarts
(11, 3, 'Fighter'), -- Ron in Battle of hogwarts
(11, 14, 'Fighter'), -- Luna in Battle of hogwarts
(11, 5, 'Fighter'), -- Ginny in Battle of hogwarts
(11, 4, 'Fighter'), -- Neville in Battle of hogwarts
(30, 6, 'Finder'), -- Dumbledore drank the potion in the cave
(30, 1, 'Finder'), -- Harry found the locket in cave
(31, 9, 'Revealer'), -- Snape’s Memories
(31, 1, 'Viewer'), -- Harry in Snape's revelation
(32, 1, 'Victor'), -- Harry won final duel
(32, 10, 'Defeated'); -- Voldemort defeated in final duel

USE hogwarts_unlocked;
INSERT INTO spell_usage (spell_id, character_id, event_id, usage_count) VALUES
(22, 2, 21, 1),  -- Reparo by Hermione on train
(2, 2, 16, 1),   -- Alohomora on door
(14, 1, 16, 1),   -- Wingardium Leviosa by Harry
(4, 10, 26, 1),   -- crucio by voldemort on harry at cemetery
(9, 22, 14, 1),   -- Patronus on train
(6, 1, 32 , 1),   -- Expelliarmus by harry in final duel
(6, 1, 6, 2),    -- Expelliarmus in Ministry Battle
(6, 5, 6, 1),    -- Stupefy by Ginny
(3, 11, 6, 1),  -- Bellatrix kills Sirius
(14, 1, 6, 1),   -- Sectumsempra attempt
(14, 1, 29, 1),  -- Sectumsempra on Draco
(3, 10, 26, 1),    -- Voldemort kills Cedric
(6, 8, 7, 1),    -- Dumbledore disarmed by Draco
(3, 9, 7, 1),  -- Snape kills dumbledore
(3, 10, 32, 1), -- Voldemort final AK in forbidden forest
(8, 22, 11, 1),   -- Remus in final battle protego
(8, 2, 6, 2),   -- Hermione uses protego
(24, 22, 11, 1),   -- Remus uses silencio in final battle
(15, 14, 2, 1), -- Luna uses Reducto
(7, 19, 6, 1),  -- Stupefy by tonks in Ministry battle
(9, 5, 2, 1),  -- patronus by ginny during da practice
(5, 1, 13, 1),  -- harry uses Imperio in Gringotts
(5, 3, 13, 1),   -- Ron uses Imperio in Gringotts
(2, 3, 13, 1),   -- Ron uses Alohomora in vault
(3, 28, 11, 1),  -- Molly kills Bellatrix
(7, 14, 6, 1),  -- Luna uses Stupefy in battle
(1, 1, 5, 1);   -- Harry uses Accio for wand

ALTER TABLE characters
ADD COLUMN image_url VARCHAR(255) NULL;

UPDATE characters
SET image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d7/Harry_Potter_character_poster.jpg'
WHERE full_name = 'Harry Potter';

UPDATE characters
SET image_url = 'https://i0.wp.com/the-art-of-autism.com/wp-content/uploads/2022/12/Hermione-Granger.jpg?fit=450%2C600&ssl=1'
WHERE full_name = 'Hermione Granger';

UPDATE characters
SET image_url = 'https://i.pinimg.com/474x/38/f2/92/38f292e8dfcb2015f7a4367451ce135b.jpg'
WHERE full_name = 'Albus Dumbledore';

UPDATE characters
SET image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a3/Lordvoldemort.jpg'
WHERE full_name = 'Tom Riddle (Voldemort)';

UPDATE characters
SET image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5e/Ron_Weasley_poster.jpg'
WHERE full_name = 'Ron Weasley';

UPDATE characters
SET image_url = 'https://upload.wikimedia.org/wikipedia/ms/thumb/0/02/Ginny~0.jpg/250px-Ginny~0.jpg'
WHERE full_name = 'Ginny Weasley';

UPDATE characters
SET image_url = 'https://contentful.harrypotter.com/usf1vwtuqyxm/t6GVMDanqSKGOKaCWi8oi/74b6816d9f913623419b98048ec87d25/LunaLovegood_WB_F5_LunaLovegoodPromoCloseUp_Promo_080615_Port.jpg?q=75&fm=jpg&w=2560'
WHERE full_name = 'Luna Lovegood';

UPDATE characters
SET image_url = 'https://contentful.harrypotter.com/usf1vwtuqyxm/4UolxO09uEsKIos6G8kIA/230774c3c9b1cfff8f5e37ab99337ba9/NevilleLongbottom_WB_F8_NevilleLongbottomFullShot_Still_080615_Port.jpg'
WHERE full_name = 'Neville Longbottom';

UPDATE characters
SET image_url = 'https://i.pinimg.com/564x/1d/39/71/1d3971b1c614ccd36f0a244b525f4799.jpg'
WHERE full_name = 'Arthur Weasley ';

UPDATE characters
SET image_url = 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRzLNtWOfkmiLSI-FTLaCuGD7GXnyIpr6dERikiTG1jD8PYIbEioDZp4TlnW1p1YIsjlCI&usqp=CAU'
WHERE full_name = 'Bellatrix Lestrange';

UPDATE characters
SET image_url = 'https://s.13.cl/sites/default/files/styles/manualcrop_1600x800/public/ar13/field-imagen/2016-06/dracomalfoy.jpg?itok=d4iw27sy'
WHERE full_name = 'Draco Malfoy';

UPDATE characters
SET image_url = 'https://contentful.harrypotter.com/usf1vwtuqyxm/5XBUzS8DcD7f60Z2gVhCgN/233d01fcb6fff903d74db8a94b522b83/bill-weasley_2_1800x1248.png?q=75&fm=jpg&w=600&h=416&fit=pad'
WHERE full_name = 'Bill Weasley';

UPDATE characters
SET image_url = 'https://i.pinimg.com/564x/07/c7/8e/07c78e2e48aa8eaa81fc9a30c3ecee34.jpg'
WHERE full_name = 'Dobby';

UPDATE characters
SET image_url = 'https://i.namu.wiki/i/B5MHK0rfJgn7DYWjUwjwZdQzmWBwyFOEymwzGsQm8pyjGjCqcpMhfR940CC0SuzO8Sm4v-vMCRI8nRGOQvrOiA.webp'
WHERE full_name = 'Lily Potter';

UPDATE characters
SET image_url = 'https://pm1.aminoapps.com/6088/42e7f3820ed325e859666213dc1fb0b76f14f7f7_hq.jpg'
WHERE full_name = 'James Potter';

UPDATE characters
SET image_url = 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSwW0ohz8O6TbqZrY0uoBTfteLrETVs_EL1Mw63SPCGP0ES8o5ohB7DhIsQWEorZoIP92M&usqp=CAUg'
WHERE full_name = 'Cedric Diggory';

UPDATE characters
SET image_url = 'https://m.media-amazon.com/images/M/MV5BMTY5NzUzNTQ2Ml5BMl5BanBnXkFtZTcwNDQxODcwNg@@._V1_.jpg'
WHERE full_name = 'Cho Chang';

UPDATE characters
SET image_url = 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSj3yQul85W_NPPMsya7mjvX1h-p95AaxZT1g&s'
WHERE full_name = 'Dolores Umbridge';

UPDATE characters
SET image_url = 'hhttps://contentful.harrypotter.com/usf1vwtuqyxm/14FPquW01bdLenhWO987Kv/b9644037fdbb442c71f9e188817e5e02/WB-F4-professor-flitwick-with-orchestra-web-landscape.jpg?q=75&fm=jpg&w=2560'
WHERE full_name = 'Filius Flitwick';

UPDATE characters
SET image_url = 'https://a1cf74336522e87f135f-2f21ace9a6cf0052456644b80fa06d4f.ssl.cf2.rackcdn.com/images/characters/large/800/Fred-Weasley.Harry-Potter-Series.webp'
WHERE full_name = 'Fred Weasley';

UPDATE characters
SET image_url = 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQawYcaU3QpXTh07mpXc_Dduq4FhvfvCKrolPBv8qFkaSIqkHBDXrInJA13uCHmuiqs6GM&usqp=CAU'
WHERE full_name = 'George Weasley';

UPDATE characters
SET image_url = 'https://preview.redd.it/on-this-day-in-the-world-of-harry-potter-garrick-ollivander-v0-xq2ryvt5fzqd1.jpeg?auto=webp&s=b781471a7ac35ac61bea7df5397e329742ef378a'
WHERE full_name = 'Garrick Ollivander';

UPDATE characters
SET image_url = 'https://i.pinimg.com/474x/3f/36/fe/3f36fe80f55965b10d55b7d7894d5bac.jpg'
WHERE full_name = 'Lucius Malfoy';

UPDATE characters
SET image_url = 'https://i.pinimg.com/736x/87/b4/f7/87b4f710429b9ba4015bade2188b032f.jpg'
WHERE full_name = 'Minerva McGonagall';

UPDATE characters
SET image_url = 'https://contentful.harrypotter.com/usf1vwtuqyxm/1OANF9OKqCf1gKy4ZKyB8w/16e1b01f32f16e6d346a531efea15f38/molly-weasley_1_1800x1248.png?w=1200&fit=fill&f=top'
WHERE full_name = 'Molly Weasley';

UPDATE characters
SET image_url = 'https://i.pinimg.com/736x/8c/38/fd/8c38fda4431038ca0996ec54eeb84059.jpg'
WHERE full_name = 'Nymphadora Tonks';

UPDATE characters
SET image_url = 'https://pm1.aminoapps.com/7709/656449bdf9cc4a08ab0d416d73324eba781a9882r1-479-480v2_hq.jpg'
WHERE full_name = 'Percy Weasley';

UPDATE characters
SET image_url = 'https://i.pinimg.com/736x/43/19/9d/43199dc67478969b16351e699c9770cd.jpg'
WHERE full_name = 'Pomona Sprout';

UPDATE characters
SET image_url = 'https://miro.medium.com/0*0XJx5zjT8fTfuIi3'
WHERE full_name = 'Peter Pettigrew';

UPDATE characters
SET image_url = 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTuxOP8Ko1hEHMo_5dqGMnPCSlhUN_wiIBqyg&s'
WHERE full_name = 'Remus Lupin';

UPDATE characters
SET image_url = 'https://popcollectibles.store/cdn/shop/files/IMG_7079_1024x1024.jpg?v=1746731246'
WHERE full_name = 'Severus Snape';

UPDATE characters
SET image_url = 'https://variety.com/wp-content/uploads/2023/12/Screen-Shot-2023-12-29-at-8.52.12-AM.png'
WHERE full_name = 'Sirius Black';


