#! /bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"

# welcome
echo -e "\n ~~ Welcome to the salon ~~ \n"

# show services 
SERVICES=$($PSQL "SELECT service_id, name FROM services")

CHOOSE_SERVICE() {

  if [[ $1 ]]
  then
    echo -e "\n$1\n"
  fi

  # show services
  echo "$SERVICES" | while read SERVICE_ID BAR NAME
  do
    echo "$SERVICE_ID) $NAME"
  done

  # choose a service
  echo -e "\nPlease, pick a service"
  read SERVICE_ID_SELECTED
  ADD_APPOINTMENT
}


ADD_APPOINTMENT() {
  # if service does not exist
  if [[ ! $SERVICE_ID_SELECTED =~ [1-3] ]]
  then
    CHOOSE_SERVICE "Please, select a valid service"
  else
    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
    SERVICE_NAME_FORMATED=$(echo $SERVICE_NAME | sed 's/^ *//; s/^[A-Z]/\L&/')
    # get customer id
    echo -e "\nWhat is your phone number?" 
    read CUSTOMER_PHONE
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
    # if not existing customer
    if [[ -z $CUSTOMER_ID ]]
    then 
      # add new customer
      echo -e "\nWhat is your first name?"
      read CUSTOMER_NAME
      INSERT_CUSTOMER=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
      # get new customer id
      CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
    else
      # get customer name
      CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")
    fi
    CUSTOMER_NAME_FORMATED=$(echo $CUSTOMER_NAME | sed 's/^ *//')
    echo -e "\nAt what time would you like to book your appointment?"
    read SERVICE_TIME
    INSERT_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")
    # confirmation message
    if [[ $INSERT_APPOINTMENT == 'INSERT 0 1' ]]
    then
      echo -e "\nI have put you down for a $SERVICE_NAME_FORMATED at $SERVICE_TIME, $CUSTOMER_NAME_FORMATED."
    else
      CHOOSE_SERVICE "There was an error setting the appointment, please try again"
    fi
  fi
}

CHOOSE_SERVICE