<div align="center">
  <img src="docs/readme/banner.svg" alt="GIU Germany Connect" width="100%">
</div>

<div align="center">

<a href="https://abdulrahmangamil70-cloud.github.io/giu-germany-connect/"><img src="https://img.shields.io/badge/live_project_page-open-2EA043?style=flat-square&logo=githubpages&logoColor=white" alt="Live project page"></a>
<img src="https://img.shields.io/badge/entities-39-E30613?style=flat-square" alt="39 entities">
<img src="https://img.shields.io/badge/tables-73-1F6FEB?style=flat-square" alt="73 tables">
<img src="https://img.shields.io/badge/foreign_keys-108-1F6FEB?style=flat-square" alt="108 foreign keys">
<img src="https://img.shields.io/badge/stored_procedures-86-E3A008?style=flat-square" alt="86 stored procedures">
<img src="https://img.shields.io/badge/functions-49-E3A008?style=flat-square" alt="49 functions">
<img src="https://img.shields.io/badge/user_stories-131-8957E5?style=flat-square" alt="131 user stories">

<img src="https://img.shields.io/badge/SQL_Server-T--SQL-CC2927?style=flat-square&logo=microsoftsqlserver&logoColor=white" alt="SQL Server and T-SQL">
<img src="https://img.shields.io/badge/ASP.NET_MVC-C%23-512BD4?style=flat-square&logo=dotnet&logoColor=white" alt="ASP.NET MVC with C#">
<img src="https://img.shields.io/badge/EF_Core-ORM-512BD4?style=flat-square" alt="Entity Framework Core">
<img src="https://img.shields.io/badge/interface-EN_%7C_DE-2EA043?style=flat-square" alt="English and German interface">

</div>

An academic opportunities and cooperation portal for the German International University in Cairo, built as the final project for the Databases course (Winter 2026).

**39 entities · 73 tables · 108 foreign keys · 86 stored procedures · 49 functions**

The portal covers what usually lives in separate systems: partner universities with their departments and programs, cooperation agreements, thesis topics with their supervisors, short programs and mobility programs, applications and their documents, interviews, course equivalencies, visiting professor stays, research projects and notifications.

## 🎬 The app in motion

<img src="docs/readme/tour.gif" alt="A tour of the running application" width="100%">

Six screens from the running application: Home, People & accounts, Academic catalogue, Grades & progress, Student profile, Partner universities. The same tour plays on the [project page](https://abdulrahmangamil70-cloud.github.io/giu-germany-connect/), where each screen is explained.

## 🖼️ Screens

| | |
|:--:|:--:|
| ![Home](screenshots/01-home.jpg)<br>**Home** | ![People and accounts](screenshots/08-people-and-accounts.jpg)<br>**People & accounts** |
| ![Academic catalogue](screenshots/02-academic-catalogue.jpg)<br>**Academic catalogue** | ![Grades and progress](screenshots/03-grades.jpg)<br>**Grades & progress** |
| ![Grade breakdown](screenshots/04-grade-breakdown.jpg)<br>**Grade breakdown** | ![Faculty](screenshots/05-faculty.jpg)<br>**Faculty** |
| ![Student profile](screenshots/06-student-profile.jpg)<br>**Student profile** | ![Partner universities](screenshots/07-partner-universities.jpg)<br>**Partner universities** |

## 🧩 Design

The relational model was drawn in yEd as an enhanced entity-relationship diagram and then implemented in Microsoft SQL Server. The full diagram is in [`docs/eerd.pdf`](docs/eerd.pdf).

- Disjoint and total specialization: a person is a student, a GIU academic, a partner professor or a company representative; a university is GIU or a partner; an agreement is mobility, research or a general MoU; an opportunity is a thesis, a short program or a mobility program.
- Union categories over the specializations.
- Weak entities for application documents and course equivalencies.
- A recursive many-to-many prerequisite on courses.

## ⚙️ Where the logic lives

The core academic and business rules are enforced by the database: 86 stored procedures and 49 functions implement the 131 user stories, and the application reaches them through a single service that calls a procedure by name. C# only validates the structure of incoming data; the database handles the business rules and operational validation. The course brief counted 82 procedures; this implementation ships 86.

## 🧱 Stack

- Microsoft SQL Server, T-SQL
- ASP.NET MVC (C#), Entity Framework Core
- yEd for the EERD
- English and German interface

## 📁 Repository layout

```
index.html          project page (GitHub Pages)
cover.png           social preview image
screenshots/        the running application
docs/eerd.pdf       the enhanced ER diagram
sql/                tables, insertions, procedures, executions
src/                the ASP.NET application
```

## ▶️ Running it

1. Create the database and run the scripts in `sql/` in this order: `Tables.sql`, `Insertions.sql`, `Procedure.sql`, then the optional `Course_Feedback.sql`, `Course_Grades.sql` and `Add_Partner_Universities.sql`.
2. Open `src/GIUGermanyConnect.sln` in Visual Studio and set the connection string in `appsettings.json` (the default uses LocalDB).
3. Run the project.

Screens in this repository and on the project page use sample data. No real accounts, photos or emails.

## 👥 Team

<div align="center">
  <img src="screenshots/09-team.jpg" alt="The team" width="620">
</div>

Abdulrahman Gamil (team lead, database design), Habeeba Ayman, Habiba Ekramy, Salma Kandil, Abdelrahman El Salhy.

## 🤝 Contributors

| Member | GitHub |
|:--|:--|
| **Abdulrahman Gamil** — team lead, database design | [@abdulrahmangamil70-cloud](https://github.com/abdulrahmangamil70-cloud) |
| **Habeeba Ayman** | — |
| **Habiba Ekramy** | [@habibaekramy6-art](https://github.com/habibaekramy6-art) |
| **Salma Kandil** | [@Salmakandil1](https://github.com/Salmakandil1) |
| **Abdelrahman El Salhy** | — |

## 🙏 Thanks

With thanks to Dr. Caroline Sabty and Aya Kandil.
