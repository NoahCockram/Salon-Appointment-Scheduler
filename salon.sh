#! /bin/bash
PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"

# main function
MAIN() {
  if [[ $1 ]]
  then
    echo -e $1
  fi
  # SERVICE_LIST=$($PSQL "SELECT * FROM services ORDER BY service_id;")
  #echo "These are the services we have available:"
  echo "$($PSQL "SELECT * FROM services ORDER BY service_id;")" | while read SERVICE_ID BAR SERVICE_NAME
  do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done
  # choose service
  echo -e "\nWhich service would you like to use today?"
  read SERVICE_ID_SELECTED
  #Grab service name for chosen id
  SERVICE=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED;")
  echo "A $SERVICE A"
  # if service doesn't exist, then number isn't on the list
  if [[ -z $SERVICE ]]
  then
    MAIN #"\nChoose an available service from the list."
  else
    # ask for their phone number
    echo -e "\nPhone number:"
    read CUSTOMER_PHONE
    #check if they are an existing customer
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE';")
    # if customer isn't in the system
    if [[ -z $CUSTOMER_ID ]]
    then
      # ask for their name
      echo -e "\nName:"
      read CUSTOMER_NAME
      INSERT_INTO_CUSTOMERS_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES ('$CUSTOMER_PHONE', '$CUSTOMER_NAME');")
      # grab customer id
      CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE';")
    else
      CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE';")
    fi
    # ask for a service time
    echo -e "What time would you like this service?"
    read SERVICE_TIME

    INSERT_INTO_APPOINTMENTS_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES ($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME');")
    if [[ $INSERT_INTO_APPOINTMENTS_RESULT == 'INSERT 0 1' ]]
    then
      echo -e "\nI have put you down for a$SERVICE at $SERVICE_TIME, $CUSTOMER_NAME."
    fi
  fi
  

}
MAIN