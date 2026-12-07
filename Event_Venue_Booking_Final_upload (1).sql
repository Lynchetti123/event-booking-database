-- Run once on an empty database. Do not run over an existing populated schema.
-- Task 2 - Question 1: Database structure
CREATE DATABASE IF NOT EXISTS event_venue_booking_test;

USE event_venue_booking_test;

-- Task 2 - Question 1: Database structure
CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(70) NOT NULL,
    surname VARCHAR(70) NOT NULL,
    email VARCHAR(160) NOT NULL UNIQUE,
    phone VARCHAR(30),
    registered_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
);

-- Task 2 - Question 1: Database structure
CREATE TABLE EventCategory (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
);

-- Task 2 - Question 1: Database structure
CREATE TABLE Event (
    event_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    event_name VARCHAR(150) NOT NULL,
    description VARCHAR(500),
    event_status ENUM('Draft', 'Published', 'Cancelled')
        NOT NULL DEFAULT 'Draft',

    FOREIGN KEY (category_id)
        REFERENCES EventCategory(category_id)
);

-- Task 2 - Question 1: Database structure
CREATE TABLE Venue (
    venue_id INT AUTO_INCREMENT PRIMARY KEY,
    venue_name VARCHAR(150) NOT NULL,
    address VARCHAR(200) NOT NULL,
    city VARCHAR(100) NOT NULL,
    postcode VARCHAR(20),
    contact_phone VARCHAR(30)
);

-- Task 2 - Question 1: Database structure
CREATE TABLE Room (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    venue_id INT NOT NULL,
    room_name VARCHAR(100) NOT NULL,
    capacity INT NOT NULL,
    accessible_capacity INT NOT NULL DEFAULT 0,

    FOREIGN KEY (venue_id)
        REFERENCES Venue(venue_id),

    CHECK (capacity > 0),
    CHECK (accessible_capacity >= 0),
    CHECK (accessible_capacity <= capacity)
);

-- Task 2 - Question 1: Database structure
CREATE TABLE EventSession (
    session_id INT AUTO_INCREMENT PRIMARY KEY,
    event_id INT NOT NULL,
    room_id INT NOT NULL,
    start_datetime DATETIME NOT NULL,
    end_datetime DATETIME NOT NULL,
    ticket_price DECIMAL(8,2) NOT NULL,

    FOREIGN KEY (event_id)
        REFERENCES Event(event_id),

    FOREIGN KEY (room_id)
        REFERENCES Room(room_id),

    CHECK (end_datetime > start_datetime),
    CHECK (ticket_price >= 0)
);

-- Task 2 - Question 1: Database structure
CREATE TABLE Booking (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    session_id INT NOT NULL,
    booking_date DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
    booking_status ENUM('Pending', 'Confirmed', 'Cancelled')
        NOT NULL DEFAULT 'Pending',

    FOREIGN KEY (customer_id)
        REFERENCES Customer(customer_id),

    FOREIGN KEY (session_id)
        REFERENCES EventSession(session_id)
);

-- Task 2 - Question 1: Database structure
CREATE TABLE Ticket (
    ticket_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    ticket_code VARCHAR(50) NOT NULL UNIQUE,
    ticket_status ENUM('Valid', 'Used', 'Cancelled')
        NOT NULL DEFAULT 'Valid',

    FOREIGN KEY (booking_id)
        REFERENCES Booking(booking_id)
);

-- Task 2 - Question 1: Database structure
CREATE TABLE Payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    amount DECIMAL(8,2) NOT NULL,
    payment_method ENUM('Card', 'Cash', 'Bank Transfer')
        NOT NULL,
    payment_status ENUM('Pending', 'Completed', 'Failed')
        NOT NULL DEFAULT 'Pending',
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (booking_id)
        REFERENCES Booking(booking_id),

    CHECK (amount >= 0)
);

-- Task 2 - Question 1: Database structure
CREATE TABLE StaffRole (
    role_id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(100) NOT NULL UNIQUE,
    role_description VARCHAR(255)
);

-- Task 2 - Question 1: Database structure
CREATE TABLE Staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    role_id INT NOT NULL,
    first_name VARCHAR(70) NOT NULL,
    surname VARCHAR(70) NOT NULL,
    email VARCHAR(160) NOT NULL UNIQUE,
    phone VARCHAR(30),

    FOREIGN KEY (role_id)
        REFERENCES StaffRole(role_id)
);

-- Task 2 - Question 1: Database structure
CREATE TABLE StaffAssignment (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    staff_id INT NOT NULL,
    session_id INT NOT NULL,
    assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (staff_id)
        REFERENCES Staff(staff_id),

    FOREIGN KEY (session_id)
        REFERENCES EventSession(session_id),

    UNIQUE (staff_id, session_id)
);

-- Task 2 - Question 1: Database structure
CREATE TABLE AccessibilityType (
    accessibility_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
);

-- Task 2 - Question 1: Database structure
CREATE TABLE AccessibilityRequest (
    request_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    accessibility_type_id INT NOT NULL,
    request_details VARCHAR(500),
    request_status ENUM('Pending', 'Approved', 'Completed', 'Rejected')
        NOT NULL DEFAULT 'Pending',
    requested_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (booking_id)
        REFERENCES Booking(booking_id),

    FOREIGN KEY (accessibility_type_id)
        REFERENCES AccessibilityType(accessibility_type_id)
);

-- Task 2 - Question 1: Database structure
CREATE TABLE AssistanceAssignment (
    assistance_id INT AUTO_INCREMENT PRIMARY KEY,
    request_id INT NOT NULL,
    staff_id INT NOT NULL,
    assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    assistance_status ENUM('Assigned', 'In Progress', 'Completed')
        NOT NULL DEFAULT 'Assigned',

    FOREIGN KEY (request_id)
        REFERENCES AccessibilityRequest(request_id),

    FOREIGN KEY (staff_id)
        REFERENCES Staff(staff_id),

    UNIQUE (request_id, staff_id)
);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer
(first_name, surname, email, phone)
VALUES
('Sarah', 'Murphy', 'sarah@example.com', '0871234567');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory
(category_name, description)
VALUES
('Concert', 'Live music performances'),
('Conference', 'Professional and business events'),
('Workshop', 'Educational and practical sessions'),
('Sports', 'Sporting events and competitions'),
('Exhibition', 'Public exhibitions and displays'),
('Food & Drink', 'Food festivals and culinary events');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event
(category_id, event_name, description, event_status)
VALUES
(1, 'Summer Music Festival',
 'Outdoor festival with live music', 'Published'),

(6, 'Dublin Food Festival',
 'Festival featuring local food vendors', 'Published'),

(2, 'Technology Conference',
 'Conference about new technology', 'Published'),

(3, 'Photography Workshop',
 'Beginner photography training', 'Draft'),

(4, 'Dublin Sports Day',
 'Community sporting event', 'Published');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue
(venue_name, address, city, postcode, contact_phone)
VALUES
('Dublin Festival Grounds',
 'Festival Road',
 'Dublin',
 NULL,
 '011234567');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room
(venue_id, room_name, capacity, accessible_capacity)
VALUES
(1, 'Main Festival Area', 5000, 100);

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession
(event_id, room_id, start_datetime, end_datetime, ticket_price)
VALUES
(1, 1, '2027-06-20 14:00:00',
 '2027-06-20 22:00:00', 45.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking
(customer_id, session_id, booking_status)
VALUES
(1, 1, 'Confirmed');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket
(booking_id, ticket_code, ticket_status)
VALUES
(1, 'SMF-001', 'Valid');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment
(booking_id, amount, payment_method, payment_status)
VALUES
(1, 45.00, 'Card', 'Completed');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole
(role_name, role_description)
VALUES
('Event Manager', 'Manages the event and staff'),
('Security', 'Keeps the event safe'),
('Ticket Checker', 'Checks tickets at the entrance'),
('Customer Support', 'Helps customers with questions'),
('Accessibility Assistant', 'Helps customers who need extra support');
-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff
(role_id, first_name, surname, email, phone)
VALUES
(1, 'James', 'OBrien', 'james.obrien@example.com', '0871111111'),
(2, 'Mark', 'Kelly', 'mark.kelly@example.com', '0872222222'),
(3, 'Emma', 'Byrne', 'emma.byrne@example.com', '0873333333'),
(4, 'Aoife', 'Ryan', 'aoife.ryan@example.com', '0874444444'),
(5, 'Daniel', 'Walsh', 'daniel.walsh@example.com', '0875555555');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment
(staff_id, session_id)
VALUES
(1, 1),
(2, 1),
(5, 1);

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType
(type_name, description)
VALUES
('Wheelchair Access', 'Accessible spaces for wheelchair users'),
('Hearing Assistance', 'Support for customers with hearing difficulties'),
('Visual Assistance', 'Support for customers with visual difficulties'),
('Accessible Seating', 'Seating for customers with accessibility needs'),
('Mobility Assistance', 'Help moving around the venue');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest
(booking_id, accessibility_type_id, request_details, request_status)
VALUES
(1, 1, 'Wheelchair accessible space needed near the entrance', 'Approved');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment
(request_id, staff_id, assistance_status)
VALUES
(1, 5, 'Assigned');

-- Task 2 - Question 2: Populate the database with sample data
USE event_venue_booking_test;

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Niamh', 'Doyle', 'sample.customer01@example.com', '0876000001'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer01@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Cian', 'Nolan', 'sample.customer02@example.com', '0876000002'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer02@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Orla', 'McCarthy', 'sample.customer03@example.com', '0876000003'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer03@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Sean', 'Reilly', 'sample.customer04@example.com', '0876000004'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer04@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Aisling', 'Kavanagh', 'sample.customer05@example.com', '0876000005'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer05@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Conor', 'Brennan', 'sample.customer06@example.com', '0876000006'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer06@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Ciara', 'Fitzgerald', 'sample.customer07@example.com', '0876000007'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer07@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Ronan', 'Murray', 'sample.customer08@example.com', '0876000008'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer08@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Eimear', 'Dunne', 'sample.customer09@example.com', '0876000009'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer09@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Darragh', 'Quinn', 'sample.customer10@example.com', '0876000010'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer10@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Saoirse', 'Gallagher', 'sample.customer11@example.com', '0876000011'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer11@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Fionn', 'Burke', 'sample.customer12@example.com', '0876000012'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer12@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Maeve', 'Hayes', 'sample.customer13@example.com', '0876000013'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer13@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Oisin', 'Flynn', 'sample.customer14@example.com', '0876000014'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer14@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Clodagh', 'Kennedy', 'sample.customer15@example.com', '0876000015'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer15@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Liam', 'Moore', 'sample.customer16@example.com', '0876000016'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer16@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Grainne', 'Casey', 'sample.customer17@example.com', '0876000017'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer17@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Evan', 'Lynch', 'sample.customer18@example.com', '0876000018'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer18@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Roisin', 'Power', 'sample.customer19@example.com', '0876000019'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer19@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Customer (first_name, surname, email, phone)
SELECT 'Patrick', 'Farrell', 'sample.customer20@example.com', '0876000020'
WHERE NOT EXISTS (SELECT 1 FROM Customer WHERE email = 'sample.customer20@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Comedy', 'Comedy events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Comedy');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Theatre', 'Theatre events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Theatre');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Dance', 'Dance events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Dance');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Film', 'Film events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Film');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Literature', 'Literature events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Literature');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Art', 'Art events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Art');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Science', 'Science events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Science');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Technology', 'Technology events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Technology');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Education', 'Education events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Education');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Charity', 'Charity events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Charity');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Family', 'Family events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Family');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Community', 'Community events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Community');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Wellness', 'Wellness events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Wellness');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Fitness', 'Fitness events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Fitness');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'History', 'History events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'History');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Culture', 'Culture events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Culture');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Fashion', 'Fashion events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Fashion');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Gaming', 'Gaming events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Gaming');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Networking', 'Networking events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Networking');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventCategory (category_name, description)
SELECT 'Outdoor', 'Outdoor events and activities'
WHERE NOT EXISTS (SELECT 1 FROM EventCategory WHERE category_name = 'Outdoor');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Comedy'), 'Dublin Comedy Night', 'Fictional event for the comedy category', 'Draft'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Dublin Comedy Night');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Theatre'), 'City Theatre Showcase', 'Fictional event for the theatre category', 'Published'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'City Theatre Showcase');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Dance'), 'Irish Dance Evening', 'Fictional event for the dance category', 'Cancelled'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Irish Dance Evening');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Film'), 'Independent Film Weekend', 'Fictional event for the film category', 'Published'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Independent Film Weekend');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Literature'), 'Dublin Book Fair', 'Fictional event for the literature category', 'Published'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Dublin Book Fair');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Art'), 'Local Artists Exhibition', 'Fictional event for the art category', 'Draft'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Local Artists Exhibition');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Science'), 'Science Discovery Day', 'Fictional event for the science category', 'Draft'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Science Discovery Day');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Technology'), 'Digital Innovation Expo', 'Fictional event for the technology category', 'Published'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Digital Innovation Expo');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Education'), 'Learning Skills Day', 'Fictional event for the education category', 'Published'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Learning Skills Day');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Charity'), 'Community Charity Gala', 'Fictional event for the charity category', 'Published'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Community Charity Gala');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Family'), 'Family Fun Saturday', 'Fictional event for the family category', 'Draft'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Family Fun Saturday');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Community'), 'Neighbourhood Celebration', 'Fictional event for the community category', 'Cancelled'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Neighbourhood Celebration');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Wellness'), 'Wellness and Mindfulness Day', 'Fictional event for the wellness category', 'Published'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Wellness and Mindfulness Day');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Fitness'), 'City Fitness Challenge', 'Fictional event for the fitness category', 'Published'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'City Fitness Challenge');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'History'), 'Dublin Heritage Talks', 'Fictional event for the history category', 'Published'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Dublin Heritage Talks');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Culture'), 'Irish Culture Weekend', 'Fictional event for the culture category', 'Draft'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Irish Culture Weekend');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Fashion'), 'Fashion Design Showcase', 'Fictional event for the fashion category', 'Published'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Fashion Design Showcase');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Gaming'), 'Gaming Community Meetup', 'Fictional event for the gaming category', 'Published'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Gaming Community Meetup');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Networking'), 'Business Networking Forum', 'Fictional event for the networking category', 'Published'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Business Networking Forum');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Event (category_id, event_name, description, event_status)
SELECT (SELECT category_id FROM EventCategory WHERE category_name = 'Outdoor'), 'Outdoor Adventure Fair', 'Fictional event for the outdoor category', 'Published'
WHERE NOT EXISTS (SELECT 1 FROM Event WHERE event_name = 'Outdoor Adventure Fair');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Northside Arts Centre', '10 Example Street', 'Dublin', 'D01 SAMPLE', '016000001'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Northside Arts Centre');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Riverbank Conference Hall', '11 Example Street', 'Dublin', 'D02 SAMPLE', '016000002'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Riverbank Conference Hall');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'City Cultural Hub', '12 Example Street', 'Dublin', 'D03 SAMPLE', '016000003'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'City Cultural Hub');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Harbour Events Centre', '13 Example Street', 'Dublin', 'D04 SAMPLE', '016000004'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Harbour Events Centre');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Phoenix Community Centre', '14 Example Street', 'Dublin', 'D05 SAMPLE', '016000005'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Phoenix Community Centre');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Grand Canal Meeting Hall', '15 Example Street', 'Dublin', 'D06 SAMPLE', '016000006'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Grand Canal Meeting Hall');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Liffey Exhibition Centre', '16 Example Street', 'Dublin', 'D07 SAMPLE', '016000007'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Liffey Exhibition Centre');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Dublin Learning Centre', '17 Example Street', 'Dublin', 'D08 SAMPLE', '016000008'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Dublin Learning Centre');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'North Dublin Sports Hall', '18 Example Street', 'Dublin', 'D09 SAMPLE', '016000009'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'North Dublin Sports Hall');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Greenfield Events Pavilion', '19 Example Street', 'Dublin', 'D01 SAMPLE', '016000010'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Greenfield Events Pavilion');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Liberty Theatre Hall', '20 Example Street', 'Dublin', 'D02 SAMPLE', '016000011'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Liberty Theatre Hall');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Smithfield Community Venue', '21 Example Street', 'Dublin', 'D03 SAMPLE', '016000012'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Smithfield Community Venue');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Docklands Innovation Centre', '22 Example Street', 'Dublin', 'D04 SAMPLE', '016000013'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Docklands Innovation Centre');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Botanic Events Hall', '23 Example Street', 'Dublin', 'D05 SAMPLE', '016000014'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Botanic Events Hall');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Temple Bar Cultural Rooms', '24 Example Street', 'Dublin', 'D06 SAMPLE', '016000015'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Temple Bar Cultural Rooms');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Riverside Activity Centre', '25 Example Street', 'Dublin', 'D07 SAMPLE', '016000016'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Riverside Activity Centre');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Parkview Assembly Hall', '26 Example Street', 'Dublin', 'D08 SAMPLE', '016000017'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Parkview Assembly Hall');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Clontarf Community Centre', '27 Example Street', 'Dublin', 'D09 SAMPLE', '016000018'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Clontarf Community Centre');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Ballymun Events Hub', '28 Example Street', 'Dublin', 'D01 SAMPLE', '016000019'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Ballymun Events Hub');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Venue (venue_name, address, city, postcode, contact_phone)
SELECT 'Finglas Cultural Centre', '29 Example Street', 'Dublin', 'D02 SAMPLE', '016000020'
WHERE NOT EXISTS (SELECT 1 FROM Venue WHERE venue_name = 'Finglas Cultural Centre');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Northside Arts Centre' ORDER BY venue_id LIMIT 1), 'Sample Event Space 01', 120, 8
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Northside Arts Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 01');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Riverbank Conference Hall' ORDER BY venue_id LIMIT 1), 'Sample Event Space 02', 150, 9
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Riverbank Conference Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 02');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'City Cultural Hub' ORDER BY venue_id LIMIT 1), 'Sample Event Space 03', 180, 10
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'City Cultural Hub' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 03');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Harbour Events Centre' ORDER BY venue_id LIMIT 1), 'Sample Event Space 04', 210, 11
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Harbour Events Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 04');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Phoenix Community Centre' ORDER BY venue_id LIMIT 1), 'Sample Event Space 05', 240, 12
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Phoenix Community Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 05');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Grand Canal Meeting Hall' ORDER BY venue_id LIMIT 1), 'Sample Event Space 06', 270, 13
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Grand Canal Meeting Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 06');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Liffey Exhibition Centre' ORDER BY venue_id LIMIT 1), 'Sample Event Space 07', 300, 14
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Liffey Exhibition Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 07');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Dublin Learning Centre' ORDER BY venue_id LIMIT 1), 'Sample Event Space 08', 330, 15
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Dublin Learning Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 08');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'North Dublin Sports Hall' ORDER BY venue_id LIMIT 1), 'Sample Event Space 09', 360, 16
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'North Dublin Sports Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 09');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Greenfield Events Pavilion' ORDER BY venue_id LIMIT 1), 'Sample Event Space 10', 390, 17
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Greenfield Events Pavilion' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 10');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Liberty Theatre Hall' ORDER BY venue_id LIMIT 1), 'Sample Event Space 11', 420, 18
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Liberty Theatre Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 11');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Smithfield Community Venue' ORDER BY venue_id LIMIT 1), 'Sample Event Space 12', 450, 19
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Smithfield Community Venue' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 12');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Docklands Innovation Centre' ORDER BY venue_id LIMIT 1), 'Sample Event Space 13', 480, 8
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Docklands Innovation Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 13');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Botanic Events Hall' ORDER BY venue_id LIMIT 1), 'Sample Event Space 14', 510, 9
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Botanic Events Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 14');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Temple Bar Cultural Rooms' ORDER BY venue_id LIMIT 1), 'Sample Event Space 15', 540, 10
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Temple Bar Cultural Rooms' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 15');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Riverside Activity Centre' ORDER BY venue_id LIMIT 1), 'Sample Event Space 16', 570, 11
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Riverside Activity Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 16');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Parkview Assembly Hall' ORDER BY venue_id LIMIT 1), 'Sample Event Space 17', 600, 12
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Parkview Assembly Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 17');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Clontarf Community Centre' ORDER BY venue_id LIMIT 1), 'Sample Event Space 18', 630, 13
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Clontarf Community Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 18');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Ballymun Events Hub' ORDER BY venue_id LIMIT 1), 'Sample Event Space 19', 660, 14
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Ballymun Events Hub' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 19');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Room (venue_id, room_name, capacity, accessible_capacity)
SELECT (SELECT venue_id FROM Venue WHERE venue_name = 'Finglas Cultural Centre' ORDER BY venue_id LIMIT 1), 'Sample Event Space 20', 690, 15
WHERE NOT EXISTS (SELECT 1 FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Finglas Cultural Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 20');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Dublin Comedy Night' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Northside Arts Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 01' ORDER BY room_id LIMIT 1), '2027-07-01 14:00:00', '2027-07-01 18:00:00', 15.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Dublin Comedy Night' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Northside Arts Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 01' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-01 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'City Theatre Showcase' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Riverbank Conference Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 02' ORDER BY room_id LIMIT 1), '2027-07-02 14:00:00', '2027-07-02 18:00:00', 16.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'City Theatre Showcase' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Riverbank Conference Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 02' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-02 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Irish Dance Evening' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'City Cultural Hub' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 03' ORDER BY room_id LIMIT 1), '2027-07-03 14:00:00', '2027-07-03 18:00:00', 17.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Irish Dance Evening' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'City Cultural Hub' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 03' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-03 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Independent Film Weekend' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Harbour Events Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 04' ORDER BY room_id LIMIT 1), '2027-07-04 14:00:00', '2027-07-04 18:00:00', 18.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Independent Film Weekend' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Harbour Events Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 04' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-04 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Dublin Book Fair' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Phoenix Community Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 05' ORDER BY room_id LIMIT 1), '2027-07-05 14:00:00', '2027-07-05 18:00:00', 19.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Dublin Book Fair' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Phoenix Community Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 05' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-05 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Local Artists Exhibition' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Grand Canal Meeting Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 06' ORDER BY room_id LIMIT 1), '2027-07-06 14:00:00', '2027-07-06 18:00:00', 20.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Local Artists Exhibition' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Grand Canal Meeting Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 06' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-06 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Science Discovery Day' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Liffey Exhibition Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 07' ORDER BY room_id LIMIT 1), '2027-07-07 14:00:00', '2027-07-07 18:00:00', 21.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Science Discovery Day' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Liffey Exhibition Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 07' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-07 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Digital Innovation Expo' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Dublin Learning Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 08' ORDER BY room_id LIMIT 1), '2027-07-08 14:00:00', '2027-07-08 18:00:00', 22.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Digital Innovation Expo' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Dublin Learning Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 08' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-08 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Learning Skills Day' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'North Dublin Sports Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 09' ORDER BY room_id LIMIT 1), '2027-07-09 14:00:00', '2027-07-09 18:00:00', 23.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Learning Skills Day' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'North Dublin Sports Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 09' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-09 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Community Charity Gala' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Greenfield Events Pavilion' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 10' ORDER BY room_id LIMIT 1), '2027-07-10 14:00:00', '2027-07-10 18:00:00', 24.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Community Charity Gala' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Greenfield Events Pavilion' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 10' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-10 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Family Fun Saturday' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Liberty Theatre Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 11' ORDER BY room_id LIMIT 1), '2027-07-11 14:00:00', '2027-07-11 18:00:00', 25.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Family Fun Saturday' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Liberty Theatre Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 11' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-11 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Neighbourhood Celebration' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Smithfield Community Venue' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 12' ORDER BY room_id LIMIT 1), '2027-07-12 14:00:00', '2027-07-12 18:00:00', 26.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Neighbourhood Celebration' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Smithfield Community Venue' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 12' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-12 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Wellness and Mindfulness Day' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Docklands Innovation Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 13' ORDER BY room_id LIMIT 1), '2027-07-13 14:00:00', '2027-07-13 18:00:00', 27.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Wellness and Mindfulness Day' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Docklands Innovation Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 13' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-13 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'City Fitness Challenge' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Botanic Events Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 14' ORDER BY room_id LIMIT 1), '2027-07-14 14:00:00', '2027-07-14 18:00:00', 28.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'City Fitness Challenge' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Botanic Events Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 14' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-14 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Dublin Heritage Talks' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Temple Bar Cultural Rooms' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 15' ORDER BY room_id LIMIT 1), '2027-07-15 14:00:00', '2027-07-15 18:00:00', 29.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Dublin Heritage Talks' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Temple Bar Cultural Rooms' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 15' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-15 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Irish Culture Weekend' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Riverside Activity Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 16' ORDER BY room_id LIMIT 1), '2027-07-16 14:00:00', '2027-07-16 18:00:00', 30.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Irish Culture Weekend' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Riverside Activity Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 16' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-16 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Fashion Design Showcase' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Parkview Assembly Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 17' ORDER BY room_id LIMIT 1), '2027-07-17 14:00:00', '2027-07-17 18:00:00', 31.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Fashion Design Showcase' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Parkview Assembly Hall' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 17' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-17 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Gaming Community Meetup' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Clontarf Community Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 18' ORDER BY room_id LIMIT 1), '2027-07-18 14:00:00', '2027-07-18 18:00:00', 32.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Gaming Community Meetup' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Clontarf Community Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 18' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-18 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Business Networking Forum' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Ballymun Events Hub' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 19' ORDER BY room_id LIMIT 1), '2027-07-19 14:00:00', '2027-07-19 18:00:00', 33.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Business Networking Forum' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Ballymun Events Hub' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 19' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-19 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
SELECT (SELECT event_id FROM Event WHERE event_name = 'Outdoor Adventure Fair' ORDER BY event_id LIMIT 1), (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Finglas Cultural Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 20' ORDER BY room_id LIMIT 1), '2027-07-20 14:00:00', '2027-07-20 18:00:00', 34.00
WHERE NOT EXISTS (SELECT 1 FROM EventSession WHERE event_id = (SELECT event_id FROM Event WHERE event_name = 'Outdoor Adventure Fair' ORDER BY event_id LIMIT 1) AND room_id = (SELECT room_id FROM Room WHERE venue_id = (SELECT venue_id FROM Venue WHERE venue_name = 'Finglas Cultural Centre' ORDER BY venue_id LIMIT 1) AND room_name = 'Sample Event Space 20' ORDER BY room_id LIMIT 1) AND start_datetime = '2027-07-20 14:00:00');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Stage Coordinator', 'Helps with stage coordinator duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Stage Coordinator');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Lighting Technician', 'Helps with lighting technician duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Lighting Technician');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Sound Technician', 'Helps with sound technician duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Sound Technician');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Box Office Assistant', 'Helps with box office assistant duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Box Office Assistant');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Usher', 'Helps with usher duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Usher');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'First Aid Officer', 'Helps with first aid officer duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'First Aid Officer');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Venue Supervisor', 'Helps with venue supervisor duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Venue Supervisor');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Volunteer Coordinator', 'Helps with volunteer coordinator duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Volunteer Coordinator');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Crowd Steward', 'Helps with crowd steward duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Crowd Steward');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Information Desk Assistant', 'Helps with information desk assistant duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Information Desk Assistant');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Access Coordinator', 'Helps with access coordinator duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Access Coordinator');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Mobility Support Worker', 'Helps with mobility support worker duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Mobility Support Worker');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Sign Language Liaison', 'Helps with sign language liaison duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Sign Language Liaison');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Guest Services Officer', 'Helps with guest services officer duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Guest Services Officer');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Transport Liaison', 'Helps with transport liaison duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Transport Liaison');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Seating Coordinator', 'Helps with seating coordinator duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Seating Coordinator');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Production Assistant', 'Helps with production assistant duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Production Assistant');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Event Photographer', 'Helps with event photographer duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Event Photographer');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Operations Assistant', 'Helps with operations assistant duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Operations Assistant');

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffRole (role_name, role_description)
SELECT 'Emergency Marshal', 'Helps with emergency marshal duties'
WHERE NOT EXISTS (SELECT 1 FROM StaffRole WHERE role_name = 'Emergency Marshal');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Stage Coordinator'), 'Ronan', 'Reilly', 'sample.staff01@example.com', '0867000001'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff01@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Lighting Technician'), 'Eimear', 'Kavanagh', 'sample.staff02@example.com', '0867000002'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff02@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Sound Technician'), 'Darragh', 'Brennan', 'sample.staff03@example.com', '0867000003'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff03@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Box Office Assistant'), 'Saoirse', 'Fitzgerald', 'sample.staff04@example.com', '0867000004'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff04@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Usher'), 'Fionn', 'Murray', 'sample.staff05@example.com', '0867000005'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff05@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'First Aid Officer'), 'Maeve', 'Dunne', 'sample.staff06@example.com', '0867000006'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff06@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Venue Supervisor'), 'Oisin', 'Quinn', 'sample.staff07@example.com', '0867000007'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff07@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Volunteer Coordinator'), 'Clodagh', 'Gallagher', 'sample.staff08@example.com', '0867000008'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff08@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Crowd Steward'), 'Liam', 'Burke', 'sample.staff09@example.com', '0867000009'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff09@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Information Desk Assistant'), 'Grainne', 'Hayes', 'sample.staff10@example.com', '0867000010'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff10@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Access Coordinator'), 'Evan', 'Flynn', 'sample.staff11@example.com', '0867000011'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff11@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Mobility Support Worker'), 'Roisin', 'Kennedy', 'sample.staff12@example.com', '0867000012'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff12@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Sign Language Liaison'), 'Patrick', 'Moore', 'sample.staff13@example.com', '0867000013'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff13@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Guest Services Officer'), 'Niamh', 'Casey', 'sample.staff14@example.com', '0867000014'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff14@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Transport Liaison'), 'Cian', 'Lynch', 'sample.staff15@example.com', '0867000015'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff15@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Seating Coordinator'), 'Orla', 'Power', 'sample.staff16@example.com', '0867000016'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff16@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Production Assistant'), 'Sean', 'Farrell', 'sample.staff17@example.com', '0867000017'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff17@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Event Photographer'), 'Aisling', 'Doyle', 'sample.staff18@example.com', '0867000018'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff18@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Operations Assistant'), 'Conor', 'Nolan', 'sample.staff19@example.com', '0867000019'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff19@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Staff (role_id, first_name, surname, email, phone)
SELECT (SELECT role_id FROM StaffRole WHERE role_name = 'Emergency Marshal'), 'Ciara', 'McCarthy', 'sample.staff20@example.com', '0867000020'
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE email = 'sample.staff20@example.com');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Step-free Entry', 'Support option: step-free entry'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Step-free Entry');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Wheelchair Companion Space', 'Support option: wheelchair companion space'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Wheelchair Companion Space');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Accessible Toilet Access', 'Support option: accessible toilet access'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Accessible Toilet Access');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Hearing Loop', 'Support option: hearing loop'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Hearing Loop');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Sign Language Interpreter', 'Support option: sign language interpreter'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Sign Language Interpreter');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Large Print Materials', 'Support option: large print materials'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Large Print Materials');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Braille Information', 'Support option: braille information'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Braille Information');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Quiet Space', 'Support option: quiet space'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Quiet Space');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Sensory Friendly Seating', 'Support option: sensory friendly seating'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Sensory Friendly Seating');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Priority Entry', 'Support option: priority entry'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Priority Entry');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Accessible Parking', 'Support option: accessible parking'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Accessible Parking');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Drop-off Assistance', 'Support option: drop-off assistance'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Drop-off Assistance');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Guide Dog Space', 'Support option: guide dog space'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Guide Dog Space');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Low Vision Guidance', 'Support option: low vision guidance'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Low Vision Guidance');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Seat Transfer Support', 'Support option: seat transfer support'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Seat Transfer Support');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Accessible Transport Advice', 'Support option: accessible transport advice'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Accessible Transport Advice');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Captioned Presentation', 'Support option: captioned presentation'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Captioned Presentation');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Companion Ticket Support', 'Support option: companion ticket support'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Companion Ticket Support');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Rest Break Support', 'Support option: rest break support'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Rest Break Support');

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityType (type_name, description)
SELECT 'Personal Assistance Meeting Point', 'Support option: personal assistance meeting point'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityType WHERE type_name = 'Personal Assistance Meeting Point');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer01@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Comedy Night' AND ve.venue_name = 'Northside Arts Centre' AND rm.room_name = 'Sample Event Space 01' AND es.start_datetime = '2027-07-01 14:00:00' ORDER BY es.session_id LIMIT 1), 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer01@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Comedy Night' AND ve.venue_name = 'Northside Arts Centre' AND rm.room_name = 'Sample Event Space 01' AND es.start_datetime = '2027-07-01 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer02@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Theatre Showcase' AND ve.venue_name = 'Riverbank Conference Hall' AND rm.room_name = 'Sample Event Space 02' AND es.start_datetime = '2027-07-02 14:00:00' ORDER BY es.session_id LIMIT 1), 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer02@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Theatre Showcase' AND ve.venue_name = 'Riverbank Conference Hall' AND rm.room_name = 'Sample Event Space 02' AND es.start_datetime = '2027-07-02 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer03@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Dance Evening' AND ve.venue_name = 'City Cultural Hub' AND rm.room_name = 'Sample Event Space 03' AND es.start_datetime = '2027-07-03 14:00:00' ORDER BY es.session_id LIMIT 1), 'Cancelled'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer03@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Dance Evening' AND ve.venue_name = 'City Cultural Hub' AND rm.room_name = 'Sample Event Space 03' AND es.start_datetime = '2027-07-03 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer04@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Independent Film Weekend' AND ve.venue_name = 'Harbour Events Centre' AND rm.room_name = 'Sample Event Space 04' AND es.start_datetime = '2027-07-04 14:00:00' ORDER BY es.session_id LIMIT 1), 'Confirmed'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer04@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Independent Film Weekend' AND ve.venue_name = 'Harbour Events Centre' AND rm.room_name = 'Sample Event Space 04' AND es.start_datetime = '2027-07-04 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer05@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Book Fair' AND ve.venue_name = 'Phoenix Community Centre' AND rm.room_name = 'Sample Event Space 05' AND es.start_datetime = '2027-07-05 14:00:00' ORDER BY es.session_id LIMIT 1), 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer05@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Book Fair' AND ve.venue_name = 'Phoenix Community Centre' AND rm.room_name = 'Sample Event Space 05' AND es.start_datetime = '2027-07-05 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer06@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Local Artists Exhibition' AND ve.venue_name = 'Grand Canal Meeting Hall' AND rm.room_name = 'Sample Event Space 06' AND es.start_datetime = '2027-07-06 14:00:00' ORDER BY es.session_id LIMIT 1), 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer06@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Local Artists Exhibition' AND ve.venue_name = 'Grand Canal Meeting Hall' AND rm.room_name = 'Sample Event Space 06' AND es.start_datetime = '2027-07-06 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer07@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Science Discovery Day' AND ve.venue_name = 'Liffey Exhibition Centre' AND rm.room_name = 'Sample Event Space 07' AND es.start_datetime = '2027-07-07 14:00:00' ORDER BY es.session_id LIMIT 1), 'Confirmed'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer07@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Science Discovery Day' AND ve.venue_name = 'Liffey Exhibition Centre' AND rm.room_name = 'Sample Event Space 07' AND es.start_datetime = '2027-07-07 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer08@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Digital Innovation Expo' AND ve.venue_name = 'Dublin Learning Centre' AND rm.room_name = 'Sample Event Space 08' AND es.start_datetime = '2027-07-08 14:00:00' ORDER BY es.session_id LIMIT 1), 'Confirmed'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer08@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Digital Innovation Expo' AND ve.venue_name = 'Dublin Learning Centre' AND rm.room_name = 'Sample Event Space 08' AND es.start_datetime = '2027-07-08 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer09@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Learning Skills Day' AND ve.venue_name = 'North Dublin Sports Hall' AND rm.room_name = 'Sample Event Space 09' AND es.start_datetime = '2027-07-09 14:00:00' ORDER BY es.session_id LIMIT 1), 'Cancelled'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer09@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Learning Skills Day' AND ve.venue_name = 'North Dublin Sports Hall' AND rm.room_name = 'Sample Event Space 09' AND es.start_datetime = '2027-07-09 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer10@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Community Charity Gala' AND ve.venue_name = 'Greenfield Events Pavilion' AND rm.room_name = 'Sample Event Space 10' AND es.start_datetime = '2027-07-10 14:00:00' ORDER BY es.session_id LIMIT 1), 'Confirmed'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer10@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Community Charity Gala' AND ve.venue_name = 'Greenfield Events Pavilion' AND rm.room_name = 'Sample Event Space 10' AND es.start_datetime = '2027-07-10 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer11@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Family Fun Saturday' AND ve.venue_name = 'Liberty Theatre Hall' AND rm.room_name = 'Sample Event Space 11' AND es.start_datetime = '2027-07-11 14:00:00' ORDER BY es.session_id LIMIT 1), 'Confirmed'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer11@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Family Fun Saturday' AND ve.venue_name = 'Liberty Theatre Hall' AND rm.room_name = 'Sample Event Space 11' AND es.start_datetime = '2027-07-11 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer12@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Neighbourhood Celebration' AND ve.venue_name = 'Smithfield Community Venue' AND rm.room_name = 'Sample Event Space 12' AND es.start_datetime = '2027-07-12 14:00:00' ORDER BY es.session_id LIMIT 1), 'Confirmed'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer12@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Neighbourhood Celebration' AND ve.venue_name = 'Smithfield Community Venue' AND rm.room_name = 'Sample Event Space 12' AND es.start_datetime = '2027-07-12 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer13@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Wellness and Mindfulness Day' AND ve.venue_name = 'Docklands Innovation Centre' AND rm.room_name = 'Sample Event Space 13' AND es.start_datetime = '2027-07-13 14:00:00' ORDER BY es.session_id LIMIT 1), 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer13@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Wellness and Mindfulness Day' AND ve.venue_name = 'Docklands Innovation Centre' AND rm.room_name = 'Sample Event Space 13' AND es.start_datetime = '2027-07-13 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer14@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Fitness Challenge' AND ve.venue_name = 'Botanic Events Hall' AND rm.room_name = 'Sample Event Space 14' AND es.start_datetime = '2027-07-14 14:00:00' ORDER BY es.session_id LIMIT 1), 'Confirmed'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer14@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Fitness Challenge' AND ve.venue_name = 'Botanic Events Hall' AND rm.room_name = 'Sample Event Space 14' AND es.start_datetime = '2027-07-14 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer15@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Heritage Talks' AND ve.venue_name = 'Temple Bar Cultural Rooms' AND rm.room_name = 'Sample Event Space 15' AND es.start_datetime = '2027-07-15 14:00:00' ORDER BY es.session_id LIMIT 1), 'Confirmed'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer15@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Heritage Talks' AND ve.venue_name = 'Temple Bar Cultural Rooms' AND rm.room_name = 'Sample Event Space 15' AND es.start_datetime = '2027-07-15 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer16@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Culture Weekend' AND ve.venue_name = 'Riverside Activity Centre' AND rm.room_name = 'Sample Event Space 16' AND es.start_datetime = '2027-07-16 14:00:00' ORDER BY es.session_id LIMIT 1), 'Confirmed'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer16@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Culture Weekend' AND ve.venue_name = 'Riverside Activity Centre' AND rm.room_name = 'Sample Event Space 16' AND es.start_datetime = '2027-07-16 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer17@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Fashion Design Showcase' AND ve.venue_name = 'Parkview Assembly Hall' AND rm.room_name = 'Sample Event Space 17' AND es.start_datetime = '2027-07-17 14:00:00' ORDER BY es.session_id LIMIT 1), 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer17@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Fashion Design Showcase' AND ve.venue_name = 'Parkview Assembly Hall' AND rm.room_name = 'Sample Event Space 17' AND es.start_datetime = '2027-07-17 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer18@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Gaming Community Meetup' AND ve.venue_name = 'Clontarf Community Centre' AND rm.room_name = 'Sample Event Space 18' AND es.start_datetime = '2027-07-18 14:00:00' ORDER BY es.session_id LIMIT 1), 'Confirmed'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer18@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Gaming Community Meetup' AND ve.venue_name = 'Clontarf Community Centre' AND rm.room_name = 'Sample Event Space 18' AND es.start_datetime = '2027-07-18 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer19@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Business Networking Forum' AND ve.venue_name = 'Ballymun Events Hub' AND rm.room_name = 'Sample Event Space 19' AND es.start_datetime = '2027-07-19 14:00:00' ORDER BY es.session_id LIMIT 1), 'Confirmed'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer19@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Business Networking Forum' AND ve.venue_name = 'Ballymun Events Hub' AND rm.room_name = 'Sample Event Space 19' AND es.start_datetime = '2027-07-19 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT (SELECT customer_id FROM Customer WHERE email = 'sample.customer20@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Outdoor Adventure Fair' AND ve.venue_name = 'Finglas Cultural Centre' AND rm.room_name = 'Sample Event Space 20' AND es.start_datetime = '2027-07-20 14:00:00' ORDER BY es.session_id LIMIT 1), 'Confirmed'
WHERE NOT EXISTS (SELECT 1 FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer20@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Outdoor Adventure Fair' AND ve.venue_name = 'Finglas Cultural Centre' AND rm.room_name = 'Sample Event Space 20' AND es.start_datetime = '2027-07-20 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer01@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Comedy Night' AND ve.venue_name = 'Northside Arts Centre' AND rm.room_name = 'Sample Event Space 01' AND es.start_datetime = '2027-07-01 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-001', 'Valid'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-001');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer02@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Theatre Showcase' AND ve.venue_name = 'Riverbank Conference Hall' AND rm.room_name = 'Sample Event Space 02' AND es.start_datetime = '2027-07-02 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-002', 'Used'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-002');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer03@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Dance Evening' AND ve.venue_name = 'City Cultural Hub' AND rm.room_name = 'Sample Event Space 03' AND es.start_datetime = '2027-07-03 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-003', 'Cancelled'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-003');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer04@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Independent Film Weekend' AND ve.venue_name = 'Harbour Events Centre' AND rm.room_name = 'Sample Event Space 04' AND es.start_datetime = '2027-07-04 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-004', 'Valid'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-004');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer05@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Book Fair' AND ve.venue_name = 'Phoenix Community Centre' AND rm.room_name = 'Sample Event Space 05' AND es.start_datetime = '2027-07-05 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-005', 'Valid'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-005');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer06@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Local Artists Exhibition' AND ve.venue_name = 'Grand Canal Meeting Hall' AND rm.room_name = 'Sample Event Space 06' AND es.start_datetime = '2027-07-06 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-006', 'Used'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-006');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer07@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Science Discovery Day' AND ve.venue_name = 'Liffey Exhibition Centre' AND rm.room_name = 'Sample Event Space 07' AND es.start_datetime = '2027-07-07 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-007', 'Valid'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-007');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer08@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Digital Innovation Expo' AND ve.venue_name = 'Dublin Learning Centre' AND rm.room_name = 'Sample Event Space 08' AND es.start_datetime = '2027-07-08 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-008', 'Valid'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-008');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer09@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Learning Skills Day' AND ve.venue_name = 'North Dublin Sports Hall' AND rm.room_name = 'Sample Event Space 09' AND es.start_datetime = '2027-07-09 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-009', 'Cancelled'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-009');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer10@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Community Charity Gala' AND ve.venue_name = 'Greenfield Events Pavilion' AND rm.room_name = 'Sample Event Space 10' AND es.start_datetime = '2027-07-10 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-010', 'Valid'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-010');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer11@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Family Fun Saturday' AND ve.venue_name = 'Liberty Theatre Hall' AND rm.room_name = 'Sample Event Space 11' AND es.start_datetime = '2027-07-11 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-011', 'Valid'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-011');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer12@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Neighbourhood Celebration' AND ve.venue_name = 'Smithfield Community Venue' AND rm.room_name = 'Sample Event Space 12' AND es.start_datetime = '2027-07-12 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-012', 'Valid'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-012');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer13@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Wellness and Mindfulness Day' AND ve.venue_name = 'Docklands Innovation Centre' AND rm.room_name = 'Sample Event Space 13' AND es.start_datetime = '2027-07-13 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-013', 'Used'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-013');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer14@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Fitness Challenge' AND ve.venue_name = 'Botanic Events Hall' AND rm.room_name = 'Sample Event Space 14' AND es.start_datetime = '2027-07-14 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-014', 'Valid'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-014');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer15@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Heritage Talks' AND ve.venue_name = 'Temple Bar Cultural Rooms' AND rm.room_name = 'Sample Event Space 15' AND es.start_datetime = '2027-07-15 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-015', 'Valid'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-015');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer16@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Culture Weekend' AND ve.venue_name = 'Riverside Activity Centre' AND rm.room_name = 'Sample Event Space 16' AND es.start_datetime = '2027-07-16 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-016', 'Valid'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-016');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer17@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Fashion Design Showcase' AND ve.venue_name = 'Parkview Assembly Hall' AND rm.room_name = 'Sample Event Space 17' AND es.start_datetime = '2027-07-17 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-017', 'Valid'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-017');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer18@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Gaming Community Meetup' AND ve.venue_name = 'Clontarf Community Centre' AND rm.room_name = 'Sample Event Space 18' AND es.start_datetime = '2027-07-18 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-018', 'Valid'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-018');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer19@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Business Networking Forum' AND ve.venue_name = 'Ballymun Events Hub' AND rm.room_name = 'Sample Event Space 19' AND es.start_datetime = '2027-07-19 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-019', 'Valid'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-019');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer20@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Outdoor Adventure Fair' AND ve.venue_name = 'Finglas Cultural Centre' AND rm.room_name = 'Sample Event Space 20' AND es.start_datetime = '2027-07-20 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 'SAMPLE-TKT-020', 'Valid'
WHERE NOT EXISTS (SELECT 1 FROM Ticket WHERE ticket_code = 'SAMPLE-TKT-020');

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer01@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Comedy Night' AND ve.venue_name = 'Northside Arts Centre' AND rm.room_name = 'Sample Event Space 01' AND es.start_datetime = '2027-07-01 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 15.00, 'Cash', 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer01@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Comedy Night' AND ve.venue_name = 'Northside Arts Centre' AND rm.room_name = 'Sample Event Space 01' AND es.start_datetime = '2027-07-01 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 15.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer02@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Theatre Showcase' AND ve.venue_name = 'Riverbank Conference Hall' AND rm.room_name = 'Sample Event Space 02' AND es.start_datetime = '2027-07-02 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 16.00, 'Card', 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer02@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Theatre Showcase' AND ve.venue_name = 'Riverbank Conference Hall' AND rm.room_name = 'Sample Event Space 02' AND es.start_datetime = '2027-07-02 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 16.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer03@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Dance Evening' AND ve.venue_name = 'City Cultural Hub' AND rm.room_name = 'Sample Event Space 03' AND es.start_datetime = '2027-07-03 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 17.00, 'Cash', 'Failed'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer03@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Dance Evening' AND ve.venue_name = 'City Cultural Hub' AND rm.room_name = 'Sample Event Space 03' AND es.start_datetime = '2027-07-03 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 17.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer04@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Independent Film Weekend' AND ve.venue_name = 'Harbour Events Centre' AND rm.room_name = 'Sample Event Space 04' AND es.start_datetime = '2027-07-04 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 18.00, 'Card', 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer04@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Independent Film Weekend' AND ve.venue_name = 'Harbour Events Centre' AND rm.room_name = 'Sample Event Space 04' AND es.start_datetime = '2027-07-04 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 18.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer05@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Book Fair' AND ve.venue_name = 'Phoenix Community Centre' AND rm.room_name = 'Sample Event Space 05' AND es.start_datetime = '2027-07-05 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 19.00, 'Cash', 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer05@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Book Fair' AND ve.venue_name = 'Phoenix Community Centre' AND rm.room_name = 'Sample Event Space 05' AND es.start_datetime = '2027-07-05 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 19.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer06@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Local Artists Exhibition' AND ve.venue_name = 'Grand Canal Meeting Hall' AND rm.room_name = 'Sample Event Space 06' AND es.start_datetime = '2027-07-06 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 20.00, 'Card', 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer06@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Local Artists Exhibition' AND ve.venue_name = 'Grand Canal Meeting Hall' AND rm.room_name = 'Sample Event Space 06' AND es.start_datetime = '2027-07-06 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 20.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer07@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Science Discovery Day' AND ve.venue_name = 'Liffey Exhibition Centre' AND rm.room_name = 'Sample Event Space 07' AND es.start_datetime = '2027-07-07 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 21.00, 'Cash', 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer07@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Science Discovery Day' AND ve.venue_name = 'Liffey Exhibition Centre' AND rm.room_name = 'Sample Event Space 07' AND es.start_datetime = '2027-07-07 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 21.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer08@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Digital Innovation Expo' AND ve.venue_name = 'Dublin Learning Centre' AND rm.room_name = 'Sample Event Space 08' AND es.start_datetime = '2027-07-08 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 22.00, 'Card', 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer08@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Digital Innovation Expo' AND ve.venue_name = 'Dublin Learning Centre' AND rm.room_name = 'Sample Event Space 08' AND es.start_datetime = '2027-07-08 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 22.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer09@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Learning Skills Day' AND ve.venue_name = 'North Dublin Sports Hall' AND rm.room_name = 'Sample Event Space 09' AND es.start_datetime = '2027-07-09 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 23.00, 'Cash', 'Failed'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer09@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Learning Skills Day' AND ve.venue_name = 'North Dublin Sports Hall' AND rm.room_name = 'Sample Event Space 09' AND es.start_datetime = '2027-07-09 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 23.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer10@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Community Charity Gala' AND ve.venue_name = 'Greenfield Events Pavilion' AND rm.room_name = 'Sample Event Space 10' AND es.start_datetime = '2027-07-10 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 24.00, 'Card', 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer10@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Community Charity Gala' AND ve.venue_name = 'Greenfield Events Pavilion' AND rm.room_name = 'Sample Event Space 10' AND es.start_datetime = '2027-07-10 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 24.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer11@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Family Fun Saturday' AND ve.venue_name = 'Liberty Theatre Hall' AND rm.room_name = 'Sample Event Space 11' AND es.start_datetime = '2027-07-11 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 25.00, 'Cash', 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer11@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Family Fun Saturday' AND ve.venue_name = 'Liberty Theatre Hall' AND rm.room_name = 'Sample Event Space 11' AND es.start_datetime = '2027-07-11 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 25.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer12@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Neighbourhood Celebration' AND ve.venue_name = 'Smithfield Community Venue' AND rm.room_name = 'Sample Event Space 12' AND es.start_datetime = '2027-07-12 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 26.00, 'Card', 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer12@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Neighbourhood Celebration' AND ve.venue_name = 'Smithfield Community Venue' AND rm.room_name = 'Sample Event Space 12' AND es.start_datetime = '2027-07-12 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 26.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer13@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Wellness and Mindfulness Day' AND ve.venue_name = 'Docklands Innovation Centre' AND rm.room_name = 'Sample Event Space 13' AND es.start_datetime = '2027-07-13 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 27.00, 'Cash', 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer13@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Wellness and Mindfulness Day' AND ve.venue_name = 'Docklands Innovation Centre' AND rm.room_name = 'Sample Event Space 13' AND es.start_datetime = '2027-07-13 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 27.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer14@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Fitness Challenge' AND ve.venue_name = 'Botanic Events Hall' AND rm.room_name = 'Sample Event Space 14' AND es.start_datetime = '2027-07-14 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 28.00, 'Card', 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer14@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Fitness Challenge' AND ve.venue_name = 'Botanic Events Hall' AND rm.room_name = 'Sample Event Space 14' AND es.start_datetime = '2027-07-14 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 28.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer15@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Heritage Talks' AND ve.venue_name = 'Temple Bar Cultural Rooms' AND rm.room_name = 'Sample Event Space 15' AND es.start_datetime = '2027-07-15 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 29.00, 'Cash', 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer15@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Heritage Talks' AND ve.venue_name = 'Temple Bar Cultural Rooms' AND rm.room_name = 'Sample Event Space 15' AND es.start_datetime = '2027-07-15 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 29.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer16@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Culture Weekend' AND ve.venue_name = 'Riverside Activity Centre' AND rm.room_name = 'Sample Event Space 16' AND es.start_datetime = '2027-07-16 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 30.00, 'Card', 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer16@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Culture Weekend' AND ve.venue_name = 'Riverside Activity Centre' AND rm.room_name = 'Sample Event Space 16' AND es.start_datetime = '2027-07-16 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 30.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer17@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Fashion Design Showcase' AND ve.venue_name = 'Parkview Assembly Hall' AND rm.room_name = 'Sample Event Space 17' AND es.start_datetime = '2027-07-17 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 31.00, 'Cash', 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer17@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Fashion Design Showcase' AND ve.venue_name = 'Parkview Assembly Hall' AND rm.room_name = 'Sample Event Space 17' AND es.start_datetime = '2027-07-17 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 31.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer18@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Gaming Community Meetup' AND ve.venue_name = 'Clontarf Community Centre' AND rm.room_name = 'Sample Event Space 18' AND es.start_datetime = '2027-07-18 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 32.00, 'Card', 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer18@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Gaming Community Meetup' AND ve.venue_name = 'Clontarf Community Centre' AND rm.room_name = 'Sample Event Space 18' AND es.start_datetime = '2027-07-18 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 32.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer19@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Business Networking Forum' AND ve.venue_name = 'Ballymun Events Hub' AND rm.room_name = 'Sample Event Space 19' AND es.start_datetime = '2027-07-19 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 33.00, 'Cash', 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer19@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Business Networking Forum' AND ve.venue_name = 'Ballymun Events Hub' AND rm.room_name = 'Sample Event Space 19' AND es.start_datetime = '2027-07-19 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 33.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer20@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Outdoor Adventure Fair' AND ve.venue_name = 'Finglas Cultural Centre' AND rm.room_name = 'Sample Event Space 20' AND es.start_datetime = '2027-07-20 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), 34.00, 'Card', 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer20@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Outdoor Adventure Fair' AND ve.venue_name = 'Finglas Cultural Centre' AND rm.room_name = 'Sample Event Space 20' AND es.start_datetime = '2027-07-20 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND amount = 34.00);

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff01@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Comedy Night' AND ve.venue_name = 'Northside Arts Centre' AND rm.room_name = 'Sample Event Space 01' AND es.start_datetime = '2027-07-01 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff01@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Comedy Night' AND ve.venue_name = 'Northside Arts Centre' AND rm.room_name = 'Sample Event Space 01' AND es.start_datetime = '2027-07-01 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff02@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Theatre Showcase' AND ve.venue_name = 'Riverbank Conference Hall' AND rm.room_name = 'Sample Event Space 02' AND es.start_datetime = '2027-07-02 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff02@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Theatre Showcase' AND ve.venue_name = 'Riverbank Conference Hall' AND rm.room_name = 'Sample Event Space 02' AND es.start_datetime = '2027-07-02 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff03@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Dance Evening' AND ve.venue_name = 'City Cultural Hub' AND rm.room_name = 'Sample Event Space 03' AND es.start_datetime = '2027-07-03 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff03@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Dance Evening' AND ve.venue_name = 'City Cultural Hub' AND rm.room_name = 'Sample Event Space 03' AND es.start_datetime = '2027-07-03 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff04@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Independent Film Weekend' AND ve.venue_name = 'Harbour Events Centre' AND rm.room_name = 'Sample Event Space 04' AND es.start_datetime = '2027-07-04 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff04@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Independent Film Weekend' AND ve.venue_name = 'Harbour Events Centre' AND rm.room_name = 'Sample Event Space 04' AND es.start_datetime = '2027-07-04 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff05@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Book Fair' AND ve.venue_name = 'Phoenix Community Centre' AND rm.room_name = 'Sample Event Space 05' AND es.start_datetime = '2027-07-05 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff05@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Book Fair' AND ve.venue_name = 'Phoenix Community Centre' AND rm.room_name = 'Sample Event Space 05' AND es.start_datetime = '2027-07-05 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff06@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Local Artists Exhibition' AND ve.venue_name = 'Grand Canal Meeting Hall' AND rm.room_name = 'Sample Event Space 06' AND es.start_datetime = '2027-07-06 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff06@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Local Artists Exhibition' AND ve.venue_name = 'Grand Canal Meeting Hall' AND rm.room_name = 'Sample Event Space 06' AND es.start_datetime = '2027-07-06 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff07@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Science Discovery Day' AND ve.venue_name = 'Liffey Exhibition Centre' AND rm.room_name = 'Sample Event Space 07' AND es.start_datetime = '2027-07-07 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff07@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Science Discovery Day' AND ve.venue_name = 'Liffey Exhibition Centre' AND rm.room_name = 'Sample Event Space 07' AND es.start_datetime = '2027-07-07 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff08@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Digital Innovation Expo' AND ve.venue_name = 'Dublin Learning Centre' AND rm.room_name = 'Sample Event Space 08' AND es.start_datetime = '2027-07-08 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff08@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Digital Innovation Expo' AND ve.venue_name = 'Dublin Learning Centre' AND rm.room_name = 'Sample Event Space 08' AND es.start_datetime = '2027-07-08 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff09@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Learning Skills Day' AND ve.venue_name = 'North Dublin Sports Hall' AND rm.room_name = 'Sample Event Space 09' AND es.start_datetime = '2027-07-09 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff09@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Learning Skills Day' AND ve.venue_name = 'North Dublin Sports Hall' AND rm.room_name = 'Sample Event Space 09' AND es.start_datetime = '2027-07-09 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff10@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Community Charity Gala' AND ve.venue_name = 'Greenfield Events Pavilion' AND rm.room_name = 'Sample Event Space 10' AND es.start_datetime = '2027-07-10 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff10@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Community Charity Gala' AND ve.venue_name = 'Greenfield Events Pavilion' AND rm.room_name = 'Sample Event Space 10' AND es.start_datetime = '2027-07-10 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff11@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Family Fun Saturday' AND ve.venue_name = 'Liberty Theatre Hall' AND rm.room_name = 'Sample Event Space 11' AND es.start_datetime = '2027-07-11 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff11@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Family Fun Saturday' AND ve.venue_name = 'Liberty Theatre Hall' AND rm.room_name = 'Sample Event Space 11' AND es.start_datetime = '2027-07-11 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff12@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Neighbourhood Celebration' AND ve.venue_name = 'Smithfield Community Venue' AND rm.room_name = 'Sample Event Space 12' AND es.start_datetime = '2027-07-12 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff12@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Neighbourhood Celebration' AND ve.venue_name = 'Smithfield Community Venue' AND rm.room_name = 'Sample Event Space 12' AND es.start_datetime = '2027-07-12 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff13@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Wellness and Mindfulness Day' AND ve.venue_name = 'Docklands Innovation Centre' AND rm.room_name = 'Sample Event Space 13' AND es.start_datetime = '2027-07-13 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff13@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Wellness and Mindfulness Day' AND ve.venue_name = 'Docklands Innovation Centre' AND rm.room_name = 'Sample Event Space 13' AND es.start_datetime = '2027-07-13 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff14@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Fitness Challenge' AND ve.venue_name = 'Botanic Events Hall' AND rm.room_name = 'Sample Event Space 14' AND es.start_datetime = '2027-07-14 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff14@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Fitness Challenge' AND ve.venue_name = 'Botanic Events Hall' AND rm.room_name = 'Sample Event Space 14' AND es.start_datetime = '2027-07-14 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff15@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Heritage Talks' AND ve.venue_name = 'Temple Bar Cultural Rooms' AND rm.room_name = 'Sample Event Space 15' AND es.start_datetime = '2027-07-15 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff15@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Heritage Talks' AND ve.venue_name = 'Temple Bar Cultural Rooms' AND rm.room_name = 'Sample Event Space 15' AND es.start_datetime = '2027-07-15 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff16@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Culture Weekend' AND ve.venue_name = 'Riverside Activity Centre' AND rm.room_name = 'Sample Event Space 16' AND es.start_datetime = '2027-07-16 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff16@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Culture Weekend' AND ve.venue_name = 'Riverside Activity Centre' AND rm.room_name = 'Sample Event Space 16' AND es.start_datetime = '2027-07-16 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff17@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Fashion Design Showcase' AND ve.venue_name = 'Parkview Assembly Hall' AND rm.room_name = 'Sample Event Space 17' AND es.start_datetime = '2027-07-17 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff17@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Fashion Design Showcase' AND ve.venue_name = 'Parkview Assembly Hall' AND rm.room_name = 'Sample Event Space 17' AND es.start_datetime = '2027-07-17 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff18@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Gaming Community Meetup' AND ve.venue_name = 'Clontarf Community Centre' AND rm.room_name = 'Sample Event Space 18' AND es.start_datetime = '2027-07-18 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff18@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Gaming Community Meetup' AND ve.venue_name = 'Clontarf Community Centre' AND rm.room_name = 'Sample Event Space 18' AND es.start_datetime = '2027-07-18 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff19@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Business Networking Forum' AND ve.venue_name = 'Ballymun Events Hub' AND rm.room_name = 'Sample Event Space 19' AND es.start_datetime = '2027-07-19 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff19@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Business Networking Forum' AND ve.venue_name = 'Ballymun Events Hub' AND rm.room_name = 'Sample Event Space 19' AND es.start_datetime = '2027-07-19 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO StaffAssignment (staff_id, session_id)
SELECT (SELECT staff_id FROM Staff WHERE email = 'sample.staff20@example.com'), (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Outdoor Adventure Fair' AND ve.venue_name = 'Finglas Cultural Centre' AND rm.room_name = 'Sample Event Space 20' AND es.start_datetime = '2027-07-20 14:00:00' ORDER BY es.session_id LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM StaffAssignment WHERE staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff20@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Outdoor Adventure Fair' AND ve.venue_name = 'Finglas Cultural Centre' AND rm.room_name = 'Sample Event Space 20' AND es.start_datetime = '2027-07-20 14:00:00' ORDER BY es.session_id LIMIT 1));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer01@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Comedy Night' AND ve.venue_name = 'Northside Arts Centre' AND rm.room_name = 'Sample Event Space 01' AND es.start_datetime = '2027-07-01 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Step-free Entry'), 'Sample request for step-free entry at the event', 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer01@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Comedy Night' AND ve.venue_name = 'Northside Arts Centre' AND rm.room_name = 'Sample Event Space 01' AND es.start_datetime = '2027-07-01 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Step-free Entry'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer02@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Theatre Showcase' AND ve.venue_name = 'Riverbank Conference Hall' AND rm.room_name = 'Sample Event Space 02' AND es.start_datetime = '2027-07-02 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Wheelchair Companion Space'), 'Sample request for wheelchair companion space at the event', 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer02@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Theatre Showcase' AND ve.venue_name = 'Riverbank Conference Hall' AND rm.room_name = 'Sample Event Space 02' AND es.start_datetime = '2027-07-02 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Wheelchair Companion Space'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer03@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Dance Evening' AND ve.venue_name = 'City Cultural Hub' AND rm.room_name = 'Sample Event Space 03' AND es.start_datetime = '2027-07-03 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Accessible Toilet Access'), 'Sample request for accessible toilet access at the event', 'Rejected'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer03@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Dance Evening' AND ve.venue_name = 'City Cultural Hub' AND rm.room_name = 'Sample Event Space 03' AND es.start_datetime = '2027-07-03 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Accessible Toilet Access'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer04@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Independent Film Weekend' AND ve.venue_name = 'Harbour Events Centre' AND rm.room_name = 'Sample Event Space 04' AND es.start_datetime = '2027-07-04 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Hearing Loop'), 'Sample request for hearing loop at the event', 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer04@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Independent Film Weekend' AND ve.venue_name = 'Harbour Events Centre' AND rm.room_name = 'Sample Event Space 04' AND es.start_datetime = '2027-07-04 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Hearing Loop'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer05@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Book Fair' AND ve.venue_name = 'Phoenix Community Centre' AND rm.room_name = 'Sample Event Space 05' AND es.start_datetime = '2027-07-05 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Sign Language Interpreter'), 'Sample request for sign language interpreter at the event', 'Approved'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer05@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Book Fair' AND ve.venue_name = 'Phoenix Community Centre' AND rm.room_name = 'Sample Event Space 05' AND es.start_datetime = '2027-07-05 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Sign Language Interpreter'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer06@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Local Artists Exhibition' AND ve.venue_name = 'Grand Canal Meeting Hall' AND rm.room_name = 'Sample Event Space 06' AND es.start_datetime = '2027-07-06 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Large Print Materials'), 'Sample request for large print materials at the event', 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer06@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Local Artists Exhibition' AND ve.venue_name = 'Grand Canal Meeting Hall' AND rm.room_name = 'Sample Event Space 06' AND es.start_datetime = '2027-07-06 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Large Print Materials'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer07@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Science Discovery Day' AND ve.venue_name = 'Liffey Exhibition Centre' AND rm.room_name = 'Sample Event Space 07' AND es.start_datetime = '2027-07-07 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Braille Information'), 'Sample request for braille information at the event', 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer07@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Science Discovery Day' AND ve.venue_name = 'Liffey Exhibition Centre' AND rm.room_name = 'Sample Event Space 07' AND es.start_datetime = '2027-07-07 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Braille Information'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer08@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Digital Innovation Expo' AND ve.venue_name = 'Dublin Learning Centre' AND rm.room_name = 'Sample Event Space 08' AND es.start_datetime = '2027-07-08 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Quiet Space'), 'Sample request for quiet space at the event', 'Approved'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer08@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Digital Innovation Expo' AND ve.venue_name = 'Dublin Learning Centre' AND rm.room_name = 'Sample Event Space 08' AND es.start_datetime = '2027-07-08 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Quiet Space'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer09@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Learning Skills Day' AND ve.venue_name = 'North Dublin Sports Hall' AND rm.room_name = 'Sample Event Space 09' AND es.start_datetime = '2027-07-09 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Sensory Friendly Seating'), 'Sample request for sensory friendly seating at the event', 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer09@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Learning Skills Day' AND ve.venue_name = 'North Dublin Sports Hall' AND rm.room_name = 'Sample Event Space 09' AND es.start_datetime = '2027-07-09 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Sensory Friendly Seating'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer10@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Community Charity Gala' AND ve.venue_name = 'Greenfield Events Pavilion' AND rm.room_name = 'Sample Event Space 10' AND es.start_datetime = '2027-07-10 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Priority Entry'), 'Sample request for priority entry at the event', 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer10@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Community Charity Gala' AND ve.venue_name = 'Greenfield Events Pavilion' AND rm.room_name = 'Sample Event Space 10' AND es.start_datetime = '2027-07-10 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Priority Entry'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer11@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Family Fun Saturday' AND ve.venue_name = 'Liberty Theatre Hall' AND rm.room_name = 'Sample Event Space 11' AND es.start_datetime = '2027-07-11 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Accessible Parking'), 'Sample request for accessible parking at the event', 'Approved'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer11@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Family Fun Saturday' AND ve.venue_name = 'Liberty Theatre Hall' AND rm.room_name = 'Sample Event Space 11' AND es.start_datetime = '2027-07-11 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Accessible Parking'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer12@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Neighbourhood Celebration' AND ve.venue_name = 'Smithfield Community Venue' AND rm.room_name = 'Sample Event Space 12' AND es.start_datetime = '2027-07-12 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Drop-off Assistance'), 'Sample request for drop-off assistance at the event', 'Rejected'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer12@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Neighbourhood Celebration' AND ve.venue_name = 'Smithfield Community Venue' AND rm.room_name = 'Sample Event Space 12' AND es.start_datetime = '2027-07-12 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Drop-off Assistance'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer13@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Wellness and Mindfulness Day' AND ve.venue_name = 'Docklands Innovation Centre' AND rm.room_name = 'Sample Event Space 13' AND es.start_datetime = '2027-07-13 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Guide Dog Space'), 'Sample request for guide dog space at the event', 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer13@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Wellness and Mindfulness Day' AND ve.venue_name = 'Docklands Innovation Centre' AND rm.room_name = 'Sample Event Space 13' AND es.start_datetime = '2027-07-13 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Guide Dog Space'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer14@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Fitness Challenge' AND ve.venue_name = 'Botanic Events Hall' AND rm.room_name = 'Sample Event Space 14' AND es.start_datetime = '2027-07-14 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Low Vision Guidance'), 'Sample request for low vision guidance at the event', 'Approved'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer14@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Fitness Challenge' AND ve.venue_name = 'Botanic Events Hall' AND rm.room_name = 'Sample Event Space 14' AND es.start_datetime = '2027-07-14 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Low Vision Guidance'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer15@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Heritage Talks' AND ve.venue_name = 'Temple Bar Cultural Rooms' AND rm.room_name = 'Sample Event Space 15' AND es.start_datetime = '2027-07-15 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Seat Transfer Support'), 'Sample request for seat transfer support at the event', 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer15@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Heritage Talks' AND ve.venue_name = 'Temple Bar Cultural Rooms' AND rm.room_name = 'Sample Event Space 15' AND es.start_datetime = '2027-07-15 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Seat Transfer Support'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer16@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Culture Weekend' AND ve.venue_name = 'Riverside Activity Centre' AND rm.room_name = 'Sample Event Space 16' AND es.start_datetime = '2027-07-16 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Accessible Transport Advice'), 'Sample request for accessible transport advice at the event', 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer16@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Culture Weekend' AND ve.venue_name = 'Riverside Activity Centre' AND rm.room_name = 'Sample Event Space 16' AND es.start_datetime = '2027-07-16 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Accessible Transport Advice'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer17@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Fashion Design Showcase' AND ve.venue_name = 'Parkview Assembly Hall' AND rm.room_name = 'Sample Event Space 17' AND es.start_datetime = '2027-07-17 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Captioned Presentation'), 'Sample request for captioned presentation at the event', 'Approved'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer17@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Fashion Design Showcase' AND ve.venue_name = 'Parkview Assembly Hall' AND rm.room_name = 'Sample Event Space 17' AND es.start_datetime = '2027-07-17 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Captioned Presentation'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer18@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Gaming Community Meetup' AND ve.venue_name = 'Clontarf Community Centre' AND rm.room_name = 'Sample Event Space 18' AND es.start_datetime = '2027-07-18 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Companion Ticket Support'), 'Sample request for companion ticket support at the event', 'Approved'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer18@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Gaming Community Meetup' AND ve.venue_name = 'Clontarf Community Centre' AND rm.room_name = 'Sample Event Space 18' AND es.start_datetime = '2027-07-18 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Companion Ticket Support'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer19@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Business Networking Forum' AND ve.venue_name = 'Ballymun Events Hub' AND rm.room_name = 'Sample Event Space 19' AND es.start_datetime = '2027-07-19 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Rest Break Support'), 'Sample request for rest break support at the event', 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer19@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Business Networking Forum' AND ve.venue_name = 'Ballymun Events Hub' AND rm.room_name = 'Sample Event Space 19' AND es.start_datetime = '2027-07-19 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Rest Break Support'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AccessibilityRequest (booking_id, accessibility_type_id, request_details, request_status)
SELECT (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer20@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Outdoor Adventure Fair' AND ve.venue_name = 'Finglas Cultural Centre' AND rm.room_name = 'Sample Event Space 20' AND es.start_datetime = '2027-07-20 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1), (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Personal Assistance Meeting Point'), 'Sample request for personal assistance meeting point at the event', 'Approved'
WHERE NOT EXISTS (SELECT 1 FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer20@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Outdoor Adventure Fair' AND ve.venue_name = 'Finglas Cultural Centre' AND rm.room_name = 'Sample Event Space 20' AND es.start_datetime = '2027-07-20 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Personal Assistance Meeting Point'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer01@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Comedy Night' AND ve.venue_name = 'Northside Arts Centre' AND rm.room_name = 'Sample Event Space 01' AND es.start_datetime = '2027-07-01 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Step-free Entry') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff01@example.com'), 'Assigned'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer01@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Comedy Night' AND ve.venue_name = 'Northside Arts Centre' AND rm.room_name = 'Sample Event Space 01' AND es.start_datetime = '2027-07-01 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Step-free Entry') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff01@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer02@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Theatre Showcase' AND ve.venue_name = 'Riverbank Conference Hall' AND rm.room_name = 'Sample Event Space 02' AND es.start_datetime = '2027-07-02 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Wheelchair Companion Space') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff02@example.com'), 'In Progress'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer02@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Theatre Showcase' AND ve.venue_name = 'Riverbank Conference Hall' AND rm.room_name = 'Sample Event Space 02' AND es.start_datetime = '2027-07-02 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Wheelchair Companion Space') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff02@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer03@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Dance Evening' AND ve.venue_name = 'City Cultural Hub' AND rm.room_name = 'Sample Event Space 03' AND es.start_datetime = '2027-07-03 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Accessible Toilet Access') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff03@example.com'), 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer03@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Dance Evening' AND ve.venue_name = 'City Cultural Hub' AND rm.room_name = 'Sample Event Space 03' AND es.start_datetime = '2027-07-03 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Accessible Toilet Access') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff03@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer04@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Independent Film Weekend' AND ve.venue_name = 'Harbour Events Centre' AND rm.room_name = 'Sample Event Space 04' AND es.start_datetime = '2027-07-04 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Hearing Loop') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff04@example.com'), 'Assigned'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer04@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Independent Film Weekend' AND ve.venue_name = 'Harbour Events Centre' AND rm.room_name = 'Sample Event Space 04' AND es.start_datetime = '2027-07-04 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Hearing Loop') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff04@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer05@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Book Fair' AND ve.venue_name = 'Phoenix Community Centre' AND rm.room_name = 'Sample Event Space 05' AND es.start_datetime = '2027-07-05 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Sign Language Interpreter') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff05@example.com'), 'Assigned'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer05@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Book Fair' AND ve.venue_name = 'Phoenix Community Centre' AND rm.room_name = 'Sample Event Space 05' AND es.start_datetime = '2027-07-05 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Sign Language Interpreter') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff05@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer06@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Local Artists Exhibition' AND ve.venue_name = 'Grand Canal Meeting Hall' AND rm.room_name = 'Sample Event Space 06' AND es.start_datetime = '2027-07-06 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Large Print Materials') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff06@example.com'), 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer06@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Local Artists Exhibition' AND ve.venue_name = 'Grand Canal Meeting Hall' AND rm.room_name = 'Sample Event Space 06' AND es.start_datetime = '2027-07-06 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Large Print Materials') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff06@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer07@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Science Discovery Day' AND ve.venue_name = 'Liffey Exhibition Centre' AND rm.room_name = 'Sample Event Space 07' AND es.start_datetime = '2027-07-07 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Braille Information') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff07@example.com'), 'Assigned'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer07@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Science Discovery Day' AND ve.venue_name = 'Liffey Exhibition Centre' AND rm.room_name = 'Sample Event Space 07' AND es.start_datetime = '2027-07-07 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Braille Information') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff07@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer08@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Digital Innovation Expo' AND ve.venue_name = 'Dublin Learning Centre' AND rm.room_name = 'Sample Event Space 08' AND es.start_datetime = '2027-07-08 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Quiet Space') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff08@example.com'), 'Assigned'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer08@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Digital Innovation Expo' AND ve.venue_name = 'Dublin Learning Centre' AND rm.room_name = 'Sample Event Space 08' AND es.start_datetime = '2027-07-08 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Quiet Space') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff08@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer09@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Learning Skills Day' AND ve.venue_name = 'North Dublin Sports Hall' AND rm.room_name = 'Sample Event Space 09' AND es.start_datetime = '2027-07-09 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Sensory Friendly Seating') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff09@example.com'), 'In Progress'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer09@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Learning Skills Day' AND ve.venue_name = 'North Dublin Sports Hall' AND rm.room_name = 'Sample Event Space 09' AND es.start_datetime = '2027-07-09 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Sensory Friendly Seating') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff09@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer10@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Community Charity Gala' AND ve.venue_name = 'Greenfield Events Pavilion' AND rm.room_name = 'Sample Event Space 10' AND es.start_datetime = '2027-07-10 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Priority Entry') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff10@example.com'), 'Assigned'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer10@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Community Charity Gala' AND ve.venue_name = 'Greenfield Events Pavilion' AND rm.room_name = 'Sample Event Space 10' AND es.start_datetime = '2027-07-10 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Priority Entry') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff10@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer11@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Family Fun Saturday' AND ve.venue_name = 'Liberty Theatre Hall' AND rm.room_name = 'Sample Event Space 11' AND es.start_datetime = '2027-07-11 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Accessible Parking') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff11@example.com'), 'Assigned'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer11@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Family Fun Saturday' AND ve.venue_name = 'Liberty Theatre Hall' AND rm.room_name = 'Sample Event Space 11' AND es.start_datetime = '2027-07-11 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Accessible Parking') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff11@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer12@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Neighbourhood Celebration' AND ve.venue_name = 'Smithfield Community Venue' AND rm.room_name = 'Sample Event Space 12' AND es.start_datetime = '2027-07-12 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Drop-off Assistance') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff12@example.com'), 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer12@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Neighbourhood Celebration' AND ve.venue_name = 'Smithfield Community Venue' AND rm.room_name = 'Sample Event Space 12' AND es.start_datetime = '2027-07-12 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Drop-off Assistance') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff12@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer13@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Wellness and Mindfulness Day' AND ve.venue_name = 'Docklands Innovation Centre' AND rm.room_name = 'Sample Event Space 13' AND es.start_datetime = '2027-07-13 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Guide Dog Space') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff13@example.com'), 'Assigned'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer13@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Wellness and Mindfulness Day' AND ve.venue_name = 'Docklands Innovation Centre' AND rm.room_name = 'Sample Event Space 13' AND es.start_datetime = '2027-07-13 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Guide Dog Space') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff13@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer14@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Fitness Challenge' AND ve.venue_name = 'Botanic Events Hall' AND rm.room_name = 'Sample Event Space 14' AND es.start_datetime = '2027-07-14 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Low Vision Guidance') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff14@example.com'), 'Assigned'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer14@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'City Fitness Challenge' AND ve.venue_name = 'Botanic Events Hall' AND rm.room_name = 'Sample Event Space 14' AND es.start_datetime = '2027-07-14 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Low Vision Guidance') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff14@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer15@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Heritage Talks' AND ve.venue_name = 'Temple Bar Cultural Rooms' AND rm.room_name = 'Sample Event Space 15' AND es.start_datetime = '2027-07-15 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Seat Transfer Support') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff15@example.com'), 'Assigned'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer15@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Dublin Heritage Talks' AND ve.venue_name = 'Temple Bar Cultural Rooms' AND rm.room_name = 'Sample Event Space 15' AND es.start_datetime = '2027-07-15 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Seat Transfer Support') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff15@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer16@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Culture Weekend' AND ve.venue_name = 'Riverside Activity Centre' AND rm.room_name = 'Sample Event Space 16' AND es.start_datetime = '2027-07-16 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Accessible Transport Advice') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff16@example.com'), 'Assigned'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer16@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Irish Culture Weekend' AND ve.venue_name = 'Riverside Activity Centre' AND rm.room_name = 'Sample Event Space 16' AND es.start_datetime = '2027-07-16 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Accessible Transport Advice') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff16@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer17@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Fashion Design Showcase' AND ve.venue_name = 'Parkview Assembly Hall' AND rm.room_name = 'Sample Event Space 17' AND es.start_datetime = '2027-07-17 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Captioned Presentation') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff17@example.com'), 'Assigned'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer17@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Fashion Design Showcase' AND ve.venue_name = 'Parkview Assembly Hall' AND rm.room_name = 'Sample Event Space 17' AND es.start_datetime = '2027-07-17 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Captioned Presentation') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff17@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer18@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Gaming Community Meetup' AND ve.venue_name = 'Clontarf Community Centre' AND rm.room_name = 'Sample Event Space 18' AND es.start_datetime = '2027-07-18 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Companion Ticket Support') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff18@example.com'), 'Assigned'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer18@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Gaming Community Meetup' AND ve.venue_name = 'Clontarf Community Centre' AND rm.room_name = 'Sample Event Space 18' AND es.start_datetime = '2027-07-18 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Companion Ticket Support') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff18@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer19@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Business Networking Forum' AND ve.venue_name = 'Ballymun Events Hub' AND rm.room_name = 'Sample Event Space 19' AND es.start_datetime = '2027-07-19 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Rest Break Support') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff19@example.com'), 'Assigned'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer19@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Business Networking Forum' AND ve.venue_name = 'Ballymun Events Hub' AND rm.room_name = 'Sample Event Space 19' AND es.start_datetime = '2027-07-19 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Rest Break Support') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff19@example.com'));

-- Task 2 - Question 2: Insert sample records
INSERT INTO AssistanceAssignment (request_id, staff_id, assistance_status)
SELECT (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer20@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Outdoor Adventure Fair' AND ve.venue_name = 'Finglas Cultural Centre' AND rm.room_name = 'Sample Event Space 20' AND es.start_datetime = '2027-07-20 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Personal Assistance Meeting Point') ORDER BY request_id LIMIT 1), (SELECT staff_id FROM Staff WHERE email = 'sample.staff20@example.com'), 'Assigned'
WHERE NOT EXISTS (SELECT 1 FROM AssistanceAssignment WHERE request_id = (SELECT request_id FROM AccessibilityRequest WHERE booking_id = (SELECT booking_id FROM Booking WHERE customer_id = (SELECT customer_id FROM Customer WHERE email = 'sample.customer20@example.com') AND session_id = (SELECT es.session_id FROM EventSession es JOIN Event ev ON es.event_id = ev.event_id JOIN Room rm ON es.room_id = rm.room_id JOIN Venue ve ON rm.venue_id = ve.venue_id WHERE ev.event_name = 'Outdoor Adventure Fair' AND ve.venue_name = 'Finglas Cultural Centre' AND rm.room_name = 'Sample Event Space 20' AND es.start_datetime = '2027-07-20 14:00:00' ORDER BY es.session_id LIMIT 1) ORDER BY booking_id LIMIT 1) AND accessibility_type_id = (SELECT accessibility_type_id FROM AccessibilityType WHERE type_name = 'Personal Assistance Meeting Point') ORDER BY request_id LIMIT 1) AND staff_id = (SELECT staff_id FROM Staff WHERE email = 'sample.staff20@example.com'));

-- Task 2 - Question 2: Add three festival bookings so Question 10 has meaningful results
INSERT INTO Booking (customer_id, session_id, booking_status)
SELECT customer_id, 1, 'Confirmed' FROM Customer
WHERE email IN ('sample.customer01@example.com', 'sample.customer02@example.com', 'sample.customer03@example.com');
-- Task 2 - Question 2: Add tickets for these extra festival bookings
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
SELECT b.booking_id, CONCAT('EXTRA-SMF-', b.booking_id), 'Valid'
FROM Booking b JOIN Customer c ON b.customer_id = c.customer_id
WHERE b.session_id = 1 AND c.email IN ('sample.customer01@example.com', 'sample.customer02@example.com', 'sample.customer03@example.com');
-- Task 2 - Question 2: Add completed payments for the extra festival bookings
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT b.booking_id, es.ticket_price, 'Card', 'Completed'
FROM Booking b JOIN Customer c ON b.customer_id = c.customer_id
JOIN EventSession es ON b.session_id = es.session_id
WHERE b.session_id = 1 AND c.email IN ('sample.customer01@example.com', 'sample.customer02@example.com', 'sample.customer03@example.com');

-- Task 2 - Question 2: Check every table has at least 20 records
SELECT 'Customer' AS table_name, COUNT(*) AS rows_found FROM Customer
UNION ALL SELECT 'EventCategory', COUNT(*) FROM EventCategory
UNION ALL SELECT 'Event', COUNT(*) FROM Event
UNION ALL SELECT 'Venue', COUNT(*) FROM Venue
UNION ALL SELECT 'Room', COUNT(*) FROM Room
UNION ALL SELECT 'EventSession', COUNT(*) FROM EventSession
UNION ALL SELECT 'Booking', COUNT(*) FROM Booking
UNION ALL SELECT 'Ticket', COUNT(*) FROM Ticket
UNION ALL SELECT 'Payment', COUNT(*) FROM Payment
UNION ALL SELECT 'StaffRole', COUNT(*) FROM StaffRole
UNION ALL SELECT 'Staff', COUNT(*) FROM Staff
UNION ALL SELECT 'StaffAssignment', COUNT(*) FROM StaffAssignment
UNION ALL SELECT 'AccessibilityType', COUNT(*) FROM AccessibilityType
UNION ALL SELECT 'AccessibilityRequest', COUNT(*) FROM AccessibilityRequest
UNION ALL SELECT 'AssistanceAssignment', COUNT(*) FROM AssistanceAssignment;

-- Task 3 - Question 1: Show all event categories
SELECT * FROM EventCategory;

-- Task 3 - Question 2: Show future sessions in date and time order
SELECT e.event_name, DATE(es.start_datetime) AS session_date,
       TIME(es.start_datetime) AS start_time
FROM EventSession es JOIN Event e ON es.event_id = e.event_id
WHERE es.start_datetime > NOW()
ORDER BY session_date, start_time;

-- Task 3 - Question 3: Show events in the Concert category
SELECT e.event_name, ec.category_name
FROM Event e JOIN EventCategory ec ON e.category_id = ec.category_id
WHERE ec.category_name = 'Concert';
-- Task 3 - Question 4: Find customer contact details by ID
SELECT customer_id, first_name, surname, email, phone
FROM Customer WHERE customer_id = 1;
USE event_venue_booking_test;

-- Task 3 - Question 5: Add a new customer
INSERT INTO Customer (first_name, surname, email, phone)
VALUES ('Test', 'Customer', 'crud.test@example.com', '0871234567');
-- Question 5: Check the new customer
SELECT * FROM Customer WHERE email = 'crud.test@example.com';

-- Task 3 - Question 6: Update the new customer's contact details
UPDATE Customer SET phone = '0879999999' WHERE email = 'crud.test@example.com';
-- Question 6: Check the updated customer
SELECT * FROM Customer WHERE email = 'crud.test@example.com';

-- Task 3 - Question 7: Schedule a new festival session in the main festival area
INSERT INTO EventSession (event_id, room_id, start_datetime, end_datetime, ticket_price)
VALUES (1, 1, '2027-06-21 14:00:00', '2027-06-21 22:00:00', 45.00);
-- Question 7: Save the new session ID
SET @new_session_id = LAST_INSERT_ID();
-- Question 7: Show the new session and event name
SELECT es.*, e.event_name FROM EventSession es
JOIN Event e ON es.event_id = e.event_id
WHERE es.session_id = @new_session_id;

-- Task 3 - Question 8: Book the new future session for an existing customer
INSERT INTO Booking (customer_id, session_id, booking_status)
VALUES (1, @new_session_id, 'Confirmed');
-- Question 8: Save the new booking ID
SET @new_booking_id = LAST_INSERT_ID();
-- Question 8: Show the new booking
SELECT * FROM Booking WHERE booking_id = @new_booking_id;

-- Task 3 - Question 9: Cancel an existing booking (not the new festival booking)
UPDATE Booking SET booking_status = 'Cancelled' WHERE booking_id = 2;
-- Question 9: Check the cancelled booking
SELECT * FROM Booking WHERE booking_id = 2;

-- Task 3 - Question 10: Show events with more than three non-cancelled bookings
SELECT e.event_name, COUNT(b.booking_id) AS total_bookings
FROM Event e JOIN EventSession es ON e.event_id = es.event_id
JOIN Booking b ON es.session_id = b.session_id
WHERE b.booking_status <> 'Cancelled'
GROUP BY e.event_id, e.event_name
HAVING COUNT(b.booking_id) > 3
ORDER BY total_bookings DESC;

-- Task 3 - Question 11: Show completed payment totals for every event
SELECT e.event_name, COALESCE(SUM(p.amount), 0) AS total_revenue
FROM Event e LEFT JOIN EventSession es ON e.event_id = es.event_id
LEFT JOIN Booking b ON es.session_id = b.session_id
LEFT JOIN Payment p ON b.booking_id = p.booking_id AND p.payment_status = 'Completed'
GROUP BY e.event_id, e.event_name
ORDER BY total_revenue DESC, e.event_name;

-- Task 3 - Question 12: Delete the test customer if no booking references them
DELETE FROM Customer WHERE email = 'crud.test@example.com'
AND NOT EXISTS (SELECT 1 FROM Booking WHERE Booking.customer_id = Customer.customer_id);
-- Question 12: Check that the customer is gone (expected count: 0)
SELECT COUNT(*) AS remaining_test_customers FROM Customer WHERE email = 'crud.test@example.com';

-- Task 3 - Question 13: Show full booking details and ticket counts
SELECT c.first_name, c.surname, e.event_name,
       DATE(es.start_datetime) AS session_date, TIME(es.start_datetime) AS start_time,
       v.venue_name, r.room_name, COUNT(t.ticket_id) AS number_of_tickets, b.booking_status
FROM Booking b JOIN Customer c ON b.customer_id = c.customer_id
JOIN EventSession es ON b.session_id = es.session_id
JOIN Event e ON es.event_id = e.event_id
JOIN Room r ON es.room_id = r.room_id
JOIN Venue v ON r.venue_id = v.venue_id
LEFT JOIN Ticket t ON b.booking_id = t.booking_id
GROUP BY b.booking_id, c.first_name, c.surname, e.event_name,
         es.start_datetime, v.venue_name, r.room_name, b.booking_status
ORDER BY es.start_datetime, b.booking_id;

-- Task 3 - Question 14: Create a view of bookings for future sessions
CREATE OR REPLACE VIEW UpcomingEventBookings AS
SELECT b.booking_id, CONCAT(c.first_name, ' ', c.surname) AS customer_name,
       e.event_name, DATE(es.start_datetime) AS session_date, v.venue_name,
       COUNT(t.ticket_id) AS number_of_tickets, b.booking_status
FROM Booking b JOIN Customer c ON b.customer_id = c.customer_id
JOIN EventSession es ON b.session_id = es.session_id
JOIN Event e ON es.event_id = e.event_id
JOIN Room r ON es.room_id = r.room_id
JOIN Venue v ON r.venue_id = v.venue_id
LEFT JOIN Ticket t ON b.booking_id = t.booking_id
WHERE es.start_datetime > NOW()
GROUP BY b.booking_id, c.first_name, c.surname, e.event_name,
         DATE(es.start_datetime), v.venue_name, b.booking_status;
-- Question 14: Display the view
SELECT * FROM UpcomingEventBookings;

-- Task 3 - Question 15: What accessibility support do customers need and who is assigned to help?
SELECT c.first_name, c.surname, e.event_name, at.type_name AS accessibility_need,
       ar.request_details, ar.request_status, s.first_name AS staff_first_name,
       s.surname AS staff_surname, aa.assistance_status
FROM AccessibilityRequest ar JOIN Booking b ON ar.booking_id = b.booking_id
JOIN Customer c ON b.customer_id = c.customer_id
JOIN EventSession es ON b.session_id = es.session_id
JOIN Event e ON es.event_id = e.event_id
JOIN AccessibilityType at ON ar.accessibility_type_id = at.accessibility_type_id
LEFT JOIN AssistanceAssignment aa ON ar.request_id = aa.request_id
LEFT JOIN Staff s ON aa.staff_id = s.staff_id
ORDER BY c.surname;

-- Task 3 - Question 16: Start a transaction for a booking, ticket and payment
START TRANSACTION;
-- Question 16: Create a booking for an existing customer and session
INSERT INTO Booking (customer_id, session_id, booking_status)
VALUES (1, @new_session_id, 'Confirmed');
-- Question 16: Save the booking ID
SET @transaction_booking_id = LAST_INSERT_ID();
-- Question 16: Add the ticket
INSERT INTO Ticket (booking_id, ticket_code, ticket_status)
VALUES (@transaction_booking_id, 'DEMO-Q16-001', 'Valid');
-- Question 16: Add the completed payment at the session price
INSERT INTO Payment (booking_id, amount, payment_method, payment_status)
SELECT @transaction_booking_id, ticket_price, 'Card', 'Completed'
FROM EventSession WHERE session_id = @new_session_id;
-- Question 16: Save all three records
COMMIT;
-- Question 16: Show the saved booking, ticket and payment
SELECT b.booking_id, b.customer_id, b.session_id, b.booking_status,
       t.ticket_id, t.ticket_code, t.ticket_status, p.payment_id, p.amount, p.payment_status
FROM Booking b JOIN Ticket t ON b.booking_id = t.booking_id
JOIN Payment p ON b.booking_id = p.booking_id
WHERE b.booking_id = @transaction_booking_id;

SELECT b.booking_id, b.customer_id, b.booking_status,
       t.ticket_code, p.amount, p.payment_status
FROM event_venue_booking_test.Booking b
JOIN event_venue_booking_test.Ticket t
ON b.booking_id = t.booking_id
JOIN event_venue_booking_test.Payment p
ON b.booking_id = p.booking_id
WHERE t.ticket_code = 'DEMO-Q16-001';

-- Task 3 - Question 17: Create the booking staff view
CREATE OR REPLACE VIEW BookingStaffView AS
SELECT c.customer_id, CONCAT(c.first_name, ' ', c.surname) AS customer_name,
       b.booking_id, e.event_name, DATE(es.start_datetime) AS session_date, b.booking_status
FROM Booking b JOIN Customer c ON b.customer_id = c.customer_id
JOIN EventSession es ON b.session_id = es.session_id
JOIN Event e ON es.event_id = e.event_id;
-- Question 17: Display the staff view
SELECT * FROM BookingStaffView;

--- Task 3 - Question 18
DROP ROLE IF EXISTS 'BookingStaffTest';

CREATE ROLE 'BookingStaffTest';

GRANT SELECT ON event_venue_booking_test.BookingStaffView
TO 'BookingStaffTest';

SHOW GRANTS FOR 'BookingStaffTest';

-- Extra transaction demonstration: ROLLBACK (not required by Question 16)
START TRANSACTION;
UPDATE Customer SET phone = '0855555555' WHERE email = 'sarah@example.com';
SELECT first_name, surname, phone FROM Customer WHERE email = 'sarah@example.com';
ROLLBACK;
SELECT first_name, surname, phone FROM Customer WHERE email = 'sarah@example.com';

ROLLBACK;
SELECT b.booking_id, b.customer_id, b.booking_status,
       t.ticket_code, p.amount, p.payment_status
FROM event_venue_booking_test.Booking b
JOIN event_venue_booking_test.Ticket t
    ON b.booking_id = t.booking_id
JOIN event_venue_booking_test.Payment p
    ON b.booking_id = p.booking_id
WHERE t.ticket_code = 'DEMO-Q16-001';