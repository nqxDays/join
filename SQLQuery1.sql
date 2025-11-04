create database academy;
use academy;

create table teachers (
    id int auto_increment primary key,
    name nvarchar(100) not null,
    surname nvarchar(100) not null
);

create table assistants (
    id int auto_increment primary key,
    teacherid int not null,
    foreign key (teacherid) references teachers(id)
);

create table curators (
    id int auto_increment primary key,
    teacherid int not null,
    foreign key (teacherid) references teachers(id)
);

create table deans (
    id int auto_increment primary key,
    teacherid int not null,
    foreign key (teacherid) references teachers(id)
);

create table heads (
    id int auto_increment primary key,
    teacherid int not null,
    foreign key (teacherid) references teachers(id)
);

create table faculties (
    id int auto_increment primary key,
    building int not null check (building between 1 and 5),
    name nvarchar(100) not null unique,
    deanid int not null,
    foreign key (deanid) references deans(id)
);

create table departments (
    id int auto_increment primary key,
    building int not null check (building between 1 and 5),
    name nvarchar(100) not null unique,
    facultyid int not null,
    headid int not null,
    foreign key (facultyid) references faculties(id),
    foreign key (headid) references heads(id)
);

create table groups (
    id int auto_increment primary key,
    name nvarchar(10) not null unique,
    year int not null check (year between 1 and 5),
    departmentid int not null,
    foreign key (departmentid) references departments(id)
);

create table groupscurators (
    id int auto_increment primary key,
    curatorid int not null,
    groupid int not null,
    foreign key (curatorid) references curators(id),
    foreign key (groupid) references groups(id)
);

create table subjects (
    id int auto_increment primary key,
    name nvarchar(100) not null unique
);

create table lectures (
    id int auto_increment primary key,
    subjectid int not null,
    teacherid int not null,
    foreign key (subjectid) references subjects(id),
    foreign key (teacherid) references teachers(id)
);

create table lecturerooms (
    id int auto_increment primary key,
    building int not null check (building between 1 and 5),
    name nvarchar(10) not null unique
);

create table schedules (
    id int auto_increment primary key,
    class int not null check (class between 1 and 8),
    dayofweek int not null check (dayofweek between 1 and 7),
    week int not null check (week between 1 and 52),
    lectureid int not null,
    lectureroomid int not null,
    foreign key (lectureid) references lectures(id),
    foreign key (lectureroomid) references lecturerooms(id)
);

create table groupslectures (
    id int auto_increment primary key,
    groupid int not null,
    lectureid int not null,
    foreign key (groupid) references groups(id),
    foreign key (lectureid) references lectures(id)
);

select distinct lr.name
from lecturerooms lr
join schedules s on lr.id = s.lectureroomid
join lectures l on s.lectureid = l.id
join teachers t on l.teacherid = t.id
where t.name = 'Edward' and t.surname = 'Hopper';


select distinct t.surname
from teachers t
join assistants a on t.id = a.teacherid
join lectures l on l.teacherid = t.id
join groupslectures gl on gl.lectureid = l.id
join groups g on gl.groupid = g.id
where g.name = 'F505';


select distinct s.name
from subjects s
join lectures l on s.id = l.subjectid
join teachers t on l.teacherid = t.id
join groupslectures gl on l.id = gl.lectureid
join groups g on gl.groupid = g.id
where t.name = 'Alex' and t.surname = 'Carmack' and g.year = 5;

select t.surname
from teachers t
where t.id not in (
    select l.teacherid
    from lectures l
    join schedules s on s.lectureid = l.id
    where s.dayofweek = 1
);

select lr.name, lr.building
from lecturerooms lr
where lr.id not in (
    select s.lectureroomid
    from schedules s
    where s.dayofweek = 3 and s.week = 2 and s.class = 3
);

select distinct t.name, t.surname
from teachers t
join departments d on d.headid = (
    select h.id from heads h where h.teacherid = t.id limit 1
)
join faculties f on f.id = d.facultyid
where f.name = 'Computer Science'
and t.id not in (
    select c.teacherid
    from curators c
    join groupscurators gc on gc.curatorid = c.id
    join groups g on gc.groupid = g.id
    join departments d2 on g.departmentid = d2.id
    where d2.name = 'Software Development'
);



select distinct building
from (
    select building from faculties
    union
    select building from departments
    union
    select building from lecturerooms
) as all_buildings;

(
 select t.name, t.surname, 'dean' as role
 from teachers t
 join deans d on d.teacherid = t.id
)
union all
(
 select t.name, t.surname, 'head'
 from teachers t
 join heads h on h.teacherid = t.id
)
union all
(
 select t.name, t.surname, 'teacher'
 from teachers t
 where t.id not in (
   select teacherid from deans
   union select teacherid from heads
   union select teacherid from curators
   union select teacherid from assistants
 )
)
union all
(
 select t.name, t.surname, 'curator'
 from teachers t
 join curators c on c.teacherid = t.id
)
union all
(
 select t.name, t.surname, 'assistant'
 from teachers t
 join assistants a on a.teacherid = t.id
);

select distinct s.dayofweek
from schedules s
join lecturerooms lr on s.lectureroomid = lr.id
where lr.building = 6 and lr.name in ('A311', 'A104');