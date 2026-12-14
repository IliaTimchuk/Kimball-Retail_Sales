/*
=============================================================
Create Database and Schemas
=============================================================
Script Purpose:
    Create the 'dwh' database and its 'bronze', 'silver', and 'gold' schemas
    on the first startup with an empty PostgreSQL data volume.
*/

CREATE DATABASE dwh;

\connect dwh

CREATE SCHEMA bronze;
CREATE SCHEMA silver;
CREATE SCHEMA gold;
