#!/bin/bash

PSQL="psql -X --username=postgres --dbname=petadoption --tuples-only -c"


USER_MENU() {
    echo -e "\n1) View Pets"
    echo -e "2) Search Pets"
    echo -e "3) Manage Pets"
    echo -e "4) Account Settings"
    echo -e "5) View User Adoption History"
    echo -e "6) View Statistics"
    echo -e "7) Exit"

    read LOGGED_IN_SELECTION

    case $LOGGED_IN_SELECTION in
        1) VIEW_PETS ;;
        2) SEARCH_PETS ;;
        3) MANAGE_PETS ;;
        4) ACCOUNT_SETTINGS ;;
        5) VIEW_ADOPTION_HISTORY ;;
        6) VIEW_STATISTICS ;;
        7) exit ;;
        *) echo -e "Invalid selection. please try again."; USER_MENU ;;
    esac
}

ACCOUNT_SETTINGS() {
    echo -e "\n~~~ Account Settings ~~~"
    echo -e "1) Change Password"
    echo -e "2) Update Phone Number"
    echo -e "3) Update Email Address"
    echo -e "4) Delete Account"
    echo -e "5) Return"
    echo -e "6) Exit"

    read ACCOUNT_SETTINGS_SELECTION
    case $ACCOUNT_SETTINGS_SELECTION in
        1) CHANGE_PASSWORD ;;
        2) UPDATE_PHONENUMBER ;;
        3) UPDATE_EMAIL ;;
        4) DELETE_ACCOUNT ;;
        5) USER_MENU ;;
        6) exit ;; 
        *) echo -e "Invalid choice. Please try again" ; ACCOUNT_SETTINGS ;;
    esac
}

MANAGE_PETS() {
    echo -e "\n~~~ Manage Pets ~~~"
    echo -e "1) Add New Pet"
    echo -e "2) Update Pet Information"
    echo -e "3) Remove Pet from Adoption List"
    echo -e "4) Return"
    echo -e "5) Exit"

    read MANAGE_PETS_SELECTION
    case $MANAGE_PETS_SELECTION in
        1) ADD_PET ;;
        2) UPDATE_PET ;;
        3) REMOVE_PET ;;
        4) USER_MENU ;;
        5) exit ;; 
        *) echo -e "Invalid choice. Please try again" ; MANAGE_PETS ;;
    esac
}

ADD_PET() {
    echo -e "\n~~~ Add New Pet ~~~"
    echo -e "Enter the corresponding number for the pet type (1 - Cat | 2 - Dog):"
    read TYPE_INPUT
    echo -e "Enter the pet breed:"
    read PET_BREED
    echo -e "Enter pet gender:"
    read PET_GENDER
    echo -e "Enter the pet age:"
    read PET_AGE
    echo -e "Enter the pet name:"
    read PET_NAME

    PET_TYPE_LABEL="Dog"
    [[ $TYPE_INPUT == 1 ]] && PET_TYPE_LABEL="Cat"

    echo -e "\nIs the following information correct? (y/n)"
    echo -e "Type: $PET_TYPE_LABEL\nBreed: $PET_BREED\nGender: $PET_GENDER\nAge: $PET_AGE\nName: $PET_NAME"
    read CORRECT_INFO

    if [[ $CORRECT_INFO == "y" || $CORRECT_INFO == "Y" ]]
    then
        $PSQL "INSERT INTO pets(name, age, gender, breed, type_id, adoption_status) VALUES('$PET_NAME', $PET_AGE, '$PET_GENDER', '$PET_BREED', $TYPE_INPUT, 'Available')"
        echo -e "\nPet added successfully."
        MANAGE_PETS
    else
        echo -e "\nOperation cancelled."
        MANAGE_PETS
    fi
}

CHANGE_PASSWORD() {
    echo -e "\nPlease enter your old password for $USERNAME:"
    read -s OLD_PASSWORD 
    echo -e "\nPlease enter your admin ID number:"
    read -s ID_INPUT

    RESULT=$($PSQL "SELECT password, admin_id FROM users INNER JOIN admins ON users.admin_id = admins.admin_id WHERE username = '$USERNAME';")
    DB_PASSWORD=$(echo "$RESULT" | awk -F '|' '{print $1}' | xargs)
    DB_ID=$(echo "$RESULT" | awk -F '|' '{print $2}' | xargs)

    if [[ "$OLD_PASSWORD" != "$DB_PASSWORD" ]]; then
        echo -e "\nIncorrect current password."
        ACCOUNT_SETTINGS
    elif [[ "$ID_INPUT" != "$DB_ID" ]]; then
        echo -e "\nIncorrect admin ID."
        ACCOUNT_SETTINGS
    else
        echo -e "\nEnter your new password:"
        read -s NEW_PASSWORD
        $PSQL "UPDATE users SET password = '$NEW_PASSWORD' WHERE username = '$USERNAME';"
        echo -e "\nPassword updated successfully."
        ACCOUNT_SETTINGS
    fi
}

UPDATE_PHONENUMBER() {
    echo -e "\nEnter your new phone number:"
    read NEW_PHONENUMBER
    $PSQL "UPDATE users SET phone = '$NEW_PHONENUMBER' WHERE username = '$USERNAME'"
    echo -e "\nPhone number updated successfully."
    ACCOUNT_SETTINGS
}

UPDATE_EMAIL() {
    echo -e "\nEnter your new email address:"
    read NEW_EMAIL
    $PSQL "UPDATE users SET email = '$NEW_EMAIL' WHERE username = '$USERNAME'"
    echo -e "\nEmail address updated successfully." 
    ACCOUNT_SETTINGS
}

DELETE_ACCOUNT() {
    echo -e "\nAre you sure? (1: Yes / 2: No)"
    read CONFIRMATION
    if [[ $CONFIRMATION == 1 ]]; then
        $PSQL "DELETE FROM users WHERE username='$USERNAME'"
        echo -e "\nAccount deleted. Exiting."
        exit
    else
        ACCOUNT_SETTINGS
    fi
}

VIEW_PETS() {
    echo -e "\n1) Cats\n2) Dogs\n3) Return\n4) Exit"
    read VIEW_PETS_SELECTION
    case $VIEW_PETS_SELECTION in
        1) CATS ;;
        2) DOGS ;;
        3) USER_MENU ;;
        4) exit ;;
        *) VIEW_PETS ;;
    esac
}

CATS() {
    $PSQL "SELECT name, breed, gender, age FROM pets WHERE type_id = 1 AND adoption_status = 'Available'"
    VIEW_PETS 
}

DOGS() {
    $PSQL "SELECT name, breed, gender, age FROM pets WHERE type_id = 2 AND adoption_status = 'Available'"
    VIEW_PETS 
}

SEARCH_PETS() {
    echo -e "\nEnter breed search term:"
    read SEARCH_TERM
    $PSQL "SELECT pet_types.name, pets.name, pets.breed FROM pets INNER JOIN pet_types ON pets.type_id = pet_types.type_id WHERE pets.breed ILIKE '%$SEARCH_TERM%'"
    USER_MENU
}

VIEW_STATISTICS() {
    $PSQL "SELECT pet_types.name, COUNT(adoptions.adoption_id) FROM pet_types LEFT JOIN pets ON pet_types.type_id = pets.type_id LEFT JOIN adoptions ON pets.pet_id = adoptions.pet_id GROUP BY pet_types.name"
    USER_MENU
}

VIEW_ADOPTION_HISTORY() {
    echo -e "\nEnter username to search:"
    read HIST_USERNAME
    $PSQL "SELECT pets.name, pets.breed, adoptions.adoption_date FROM adoptions INNER JOIN pets ON adoptions.pet_id = pets.pet_id WHERE adoptions.username = '$HIST_USERNAME'"
    USER_MENU
}

# Add missing placeholders so the Case statements don't break
UPDATE_PET() { echo "Update Pet logic goes here"; MANAGE_PETS; }
REMOVE_PET() { echo "Remove Pet logic goes here"; MANAGE_PETS; }

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# 2. EXECUTION START (The Main Logic)
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

echo -e "\nAdmin Login"
echo -n "Enter username: "
read USERNAME
echo -n "Enter password: "
read -s PASSWORD
echo -e "\nEnter id number: "
read IDNUM

CHECK_LOGIN=$($PSQL "SELECT u.username FROM users u INNER JOIN admins a ON u.admin_id = a.admin_id WHERE u.username='$USERNAME' AND u.password='$PASSWORD' AND a.admin_id=$IDNUM")

if [[ -z $(echo "$CHECK_LOGIN" | xargs) ]]
then
    echo -e "\nInvalid Login."
    exit
else
    echo -e "\nWelcome back, $USERNAME"
    USER_MENU
fi