This is a simple automated salon appointment scheduler.

salon.sh is a Bash script designed to take in a user input for an appointment, and the insert this appointment into the database while respecting entity relationships. It is recommended you check the code as the PSQL variable will require establishing a username and password permissions for the postgreSQL queries.

salon.sql is a postgreSQL file which creates a database to hold the appointments and customer details for those appointments. It is initialised with three services in the public.services table. For the sake of the "DROP DATABASE salon", "CREATE DATABASE salon" and "\c salon" statements, it is recommended that you run this via a psql statement on the command line using the '-f' option.
