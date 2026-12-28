# GO4TRAVEL

Travel package booking system for ISP551 (UiTM), group **Brain 2 Business (B2B)**.

Customers browse travel packages, book for one or more travellers, pay a deposit or the full amount by uploading a receipt, and track their bookings. Staff manage packages, the trip calendar, pending payments, refunds and customer bookings.

## Technology
- Java 8, Servlet 3.1, JSP
- NetBeans 8.2 (Ant web project), GlassFish 4.1.1
- MySQL (HeidiSQL) or Java DB (Derby)
- Flow: JSP view -> Handler servlet -> DA (JDBC) -> database

## Project structure
- `src/java/com/go4travel/` : `handler/` (servlets), `da/` (database access), `domain/` (entity classes), `util/`, `connection/`
- `web/views/customer/`, `web/views/staff/` : JSP pages
- `sql/` : database schema, seed data and ALTER scripts

## Setup
1. Clone or download this repository and open the folder in NetBeans (File > Open Project).
2. Create the database in MySQL (HeidiSQL): run `sql/01_schema_mysql.sql`, then `sql/02_seed_derby.sql`.
   If your database already exists, also run `sql/ALTER_Traveler_documents.sql` and `sql/ALTER_TravelPackage_image.sql` once.
3. Copy `src/java/db.properties.example` to `src/java/db.properties` and enter your MySQL user and password.
4. Add the `mysql-connector-java` library to the project (Properties > Libraries).
5. Clean and Build, then Run. Open `http://localhost:8080/ISP551/`.

## Deploy (Render + TiDB Cloud, free)
See `PANDUAN_RENDER_TIDB.md`. Database and upload settings come from environment variables (`DB_URL`, `DB_USER`, `DB_PASSWORD`, `STORAGE=db`); the same code still runs locally with `db.properties`.

## Demo accounts
| Role | Login | Password |
|---|---|---|
| Customer | `ali`, `siti` or `hafiz` | `password` |
| Staff | Staff ID `1` or `2` | `staff123` |
| Manager | Staff ID `3` | `manager123` |

These are demo accounts only. Change them before any real use.

## Business rules
- Slots are deducted when staff verify the first payment.
- Booking closes 30 days before departure.
- Within 60 days of departure, only full payment is allowed.
- Customers can cancel until 30 days before departure. Refund: 75% (60 days or more) or 50% (30 to 59 days).
- Staff can add up to 5 photos per travel package.

## Team
Brain 2 Business (B2B), ISP551, UiTM.
