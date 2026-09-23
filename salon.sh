#!/bin/bash

# Replace this with whatever the name for your server and username are, and to enter passwords without prompt if need be.
PSQL="psql --username=USERNAME --dbname=salon --no-align -t -c"

# Main function
MAIN() {
  if [[ $1 ]] # If there is an argument, echo it and terminate. The purpose of this becomes clear later on.
  then
    echo -e $1
  fi

  # Print out, in a human-readable format, a list of available services as provided by the database
  echo "$($PSQL "SELECT * FROM services ORDER BY service_id;")" | while read SERVICE_ID BAR SERVICE_NAME
  do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done
  # Choose service
  echo -e "\nWhich service would you like to use today?"
  read SERVICE_ID_SELECTED
  # Grab service name for chosen id from the database
  SERVICE=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED;")
  echo "A $SERVICE A"
  # If service doesn't exist, then number isn't on the list, so we execute main again (with an argument) to echo a statement and terminate the program.
  if [[ -z $SERVICE ]]
  then
    MAIN "\nChoose an available service from the list."
  else
    # Ask for their phone number
    echo -e "\nPhone number:"
    read CUSTOMER_PHONE
    # Check if they are an existing customer
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE';")
    # If customer isn't in the database
    if [[ -z $CUSTOMER_ID ]]
    then
      # Ask for their name
      echo -e "\nName:"
      read CUSTOMER_NAME
      INSERT_INTO_CUSTOMERS_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES ('$CUSTOMER_PHONE', '$CUSTOMER_NAME');")
      # Grab customer id from database
      CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE';")
    else
      CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE';")
    fi
    # Ask for a service time
    echo -e "What time would you like this service?"
    # Ask for appointment time
    read SERVICE_TIME

    # Insert appointment into database
    INSERT_INTO_APPOINTMENTS_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES ($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME');")
    if [[ $INSERT_INTO_APPOINTMENTS_RESULT == 'INSERT 0 1' ]]
    then
      # Tell the customer that the appointment insertion into the database was successful.
      echo -e "\nI have put you down for a$SERVICE at $SERVICE_TIME, $CUSTOMER_NAME."
    fi
  fi
  

}
MAIN