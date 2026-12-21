# GIU Germany Connect

An academic opportunities and cooperation portal for the German International University in Cairo, built as the final project for the Databases course (Winter 2026).

**39 entities · 73 tables · 108 foreign keys · 86 stored procedures · 49 functions**

The portal covers what usually lives in separate systems: partner universities with their departments and programs, cooperation agreements, thesis topics with their supervisors, short programs and mobility programs, applications and their documents, interviews, course equivalencies, visiting professor stays, research projects and notifications.

## Design

The relational model was drawn in yEd as an enhanced entity-relationship diagram and then implemented in Microsoft SQL Server.

- Disjoint and total specialization: a person is a student, a GIU academic, a partner professor or a company representative; a university is GIU or a partner; an agreement is mobility, research or a general MoU; an opportunity is a thesis, a short program or a mobility program.
- Union categories over the specializations.
- Weak entities for application documents and course equivalencies.
- A recursive many-to-many prerequisite on courses.

## Where the logic lives

The core academic and business rules are enforced by the database: 86 stored procedures and 49 functions implement the 131 user stories, and the application reaches them through a single service that calls a procedure by name. C# only validates the structure of incoming data; the database handles the business rules and operational validation. The course brief counted 82 procedures; this implementation ships 86.

## Stack

- Microsoft SQL Server, T-SQL
- ASP.NET MVC (C#), Entity Framework Core
- yEd for the EERD
- English and German interface

## Repository layout

```
index.html          project page (GitHub Pages)
cover.png           social preview image
screenshots/        the running application
docs/eerd.pdf       the enhanced ER diagram
sql/                tables, insertions, procedures, executions
src/                the ASP.NET application
```

## Running it

1. Create the database and run the scripts in `sql/` in this order: `Tables.sql`, `Insertions.sql`, `Procedure.sql`, then the optional `Course_Feedback.sql`, `Course_Grades.sql` and `Add_Partner_Universities.sql`.
2. Open `src/GIUGermanyConnect.sln` in Visual Studio and set the connection string in `appsettings.json` (the default uses LocalDB).
3. Run the project.

Screens in this repository and on the project page use sample data. No real accounts, photos or emails.

## Team

Abdulrahman Gamil (team lead, database design), Habeeba Ayman, Habiba Ekramy, Salma Kandil, Abdelrahman El Salhy.

With thanks to Dr. Caroline Sabty and Aya Kandil.
