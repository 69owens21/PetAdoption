#!/bin/bash

# =========================================================================
# System Architecture & ER Relationships 
# • pet_types -> pets (1:M): Standardizes inventory lookups.
# • users <-> pets (M:M): Handled cleanly via 'adoptions' junction table.
# • users -> adoptions (1:M): One user, multiple transaction records.
# • pets -> adoptions (1:M): Separates adoption event from core inventory.
# =========================================================================

PSQL="psql -X --username=postgres --dbname=petadoption --tuples-only -c"

echo -e "\n~~~~~ Welcome to the Pet Adoption Center! ~~~~~\n   Where you can find your furrrever friend!"

CREATE_LOGIN() {
    echo -e "\nPlease create an account or log in to get started."
    echo -e "1) Create Account" 
    echo -e "2) Log In" 
    echo -e "3) Exit" 

    read CREATE_LOGIN_SELECTION

    case $CREATE_LOGIN_SELECTION in
        1) CREATE_ACCOUNT ;;
        2) LOG_IN ;;
        3) exit ;;
        *) echo -e "\nInvalid option. Please select 1, 2, or 3."; CREATE_LOGIN ;;
    esac
}

CREATE_ACCOUNT() {
    echo -e "\n~~~ Account Creation ~~~~"
    echo -e "\nPlease enter a username:"
    read USERNAME
    
    # =========================================================================
    # Business Validation (if/else logic)
    # • Acts as the primary defense layer before data hits the database.
    # • Uses conditional flags like [[ -n ]] to validate user input, ensuring 
    #   duplicate usernames/emails are rejected before an INSERT is attempted.
    # =========================================================================
    CHECK_IF_USER_EXISTS=$($PSQL "SELECT username FROM users WHERE username='$USERNAME'")
    
    if [[ -n $(echo "$CHECK_IF_USER_EXISTS" | xargs) ]]
    then
        echo -e "\n$USERNAME already taken. Please try again"
        CREATE_ACCOUNT
    else
        echo -e "\nPlease enter a password:"
        
        # =========================================================================
        #  Secure Input Handling
        # • Demonstrates foundational security awareness by using the 'read -s' flag.
        # • Ensures sensitive credential data is never echoed to the terminal.
        # =========================================================================
        read -s PASSWORD
        echo -e "\nPlease enter your email address."
        read EMAIL
        
        CHECK_IF_EMAIL_EXISTS=$($PSQL "SELECT email FROM users WHERE email='$EMAIL'")
        if [[ -n $(echo "$CHECK_IF_EMAIL_EXISTS" | xargs) ]]
        then
            echo -e "\n$EMAIL already taken. Please try again or Log in."
            CREATE_ACCOUNT
        else
            echo -e "\nPlease enter your phone number."
            read PHONENUMBER
            
            CHECK_IF_PHONE_EXISTS=$($PSQL "SELECT phone FROM users WHERE phone='$PHONENUMBER'")
            if [[ -n $(echo "$CHECK_IF_PHONE_EXISTS" | xargs) ]]
            then
                echo -e "\n$PHONENUMBER already taken. Please try again or Log in."
                CREATE_ACCOUNT
            else
                echo -e "\nCreating account..."
                INSERT_ACCOUNT_DETAILS=$($PSQL "INSERT INTO users(username, password, email, phone) VALUES ('$USERNAME', '$PASSWORD', '$EMAIL', '$PHONENUMBER')")
                
                if [[ $(echo "$INSERT_ACCOUNT_DETAILS" | xargs) == "INSERT 0 1" ]]
                then
                    echo -e "\nAccount created successfully. You can now login."
                    LOG_IN
                else
                    echo -e "\nERROR. Please try again."
                    CREATE_ACCOUNT
                fi
            fi
        fi
    fi
}

LOG_IN() {
    echo -e "\nPlease enter your username:"
    read USERNAME
    
    CHECK_IF_USER_EXISTS=$($PSQL "SELECT username FROM users WHERE username='$USERNAME'")
    
    if [[ -z $(echo "$CHECK_IF_USER_EXISTS" | xargs) ]]
    then
        echo -e "\nUsername invalid. Please try again, or create an account."
        CREATE_LOGIN
    else
        echo -e "\nPlease enter your password:"
        read -s PASSWORD
        
        # =========================================================================
        # Bridging Environments & Data Sanitization
        # • Command Substitution $(): Captures raw database outputs directly 
        #   into local shell variables.
        # • Pipeline Integration (xargs): Cleanly strips away trailing whitespace 
        #   and newlines from PostgreSQL, ensuring string comparisons are accurate.
        # =========================================================================
        LOG_IN_ACCOUNT=$($PSQL "SELECT username FROM users WHERE username = '$USERNAME' AND password = '$PASSWORD'")

        if [[ -z $(echo "$LOG_IN_ACCOUNT" | xargs) ]]
        then
            echo -e "\nInvalid password. Please try again."
            LOG_IN
        else 
            USER_MENU
        fi
    fi
}

USER_MENU() {
    echo -e "\nWelcome back $USERNAME!"
    echo -e "What would you like to do today?"
    echo -e "1) View Available Pets"
    echo -e "2) Search Pets by Breed"
    echo -e "3) Adopt a Pet"
    echo -e "4) Account Settings"
    echo -e "5) View Your Adoption History"
    echo -e "6) View Shelter Statistics"
    echo -e "7) Log Out"
    echo -e "8) Exit"

    read LOGGED_IN_SELECTION

    # =========================================================================
    # Scalable Routing (Bash Control Flow)
    # • Uses 'case' statements to drive core navigation instead of fragile 
    #   if/elif chains.
    # • Routes user inputs to specific functions, creating a modular, easily 
    #   expandable command-line interface.
    # =========================================================================
    case $LOGGED_IN_SELECTION in
        1) VIEW_PETS ;;
        2) SEARCH_PETS ;;
        3) ADOPT_PET ;;
        4) ACCOUNT_SETTINGS ;;
        5) VIEW_ADOPTION_HISTORY ;;
        6) VIEW_STATISTICS ;;
        7) CREATE_LOGIN ;;
        8) exit ;;
        *) echo -e "Invalid selection. please try again."; USER_MENU ;;
    esac
}

VIEW_PETS() {
    echo -e "\n1) Cats"
    echo -e "2) Dogs"
    echo -e "3) Return"
    echo -e "4) Exit"
    read VIEW_PETS_SELECTION

    case $VIEW_PETS_SELECTION in
        1) CATS ;;
        2) DOGS ;;
        3) USER_MENU ;;
        4) exit ;;
        *) echo -e "Invalid selection. Please try again."; VIEW_PETS ;;
    esac
}

CATS() {
    echo -e "\n~~~~ Cats available for adoption ~~~~"
    SHOW_ALL_CATS=$($PSQL "SELECT name, breed, gender, age FROM pets WHERE type_id = 1 AND adoption_status = 'Available'")
    
    if [[ -z $(echo "$SHOW_ALL_CATS" | xargs) ]]
    then
        echo "No cats available at this time."
    else
        echo "$SHOW_ALL_CATS"
    fi
    VIEW_PETS 
}

DOGS() {
    echo -e "\n~~~~ Dogs available for adoption ~~~~"
    SHOW_ALL_DOGS=$($PSQL "SELECT name, breed, gender, age FROM pets WHERE type_id = 2 AND adoption_status = 'Available'")
    
    if [[ -z $(echo "$SHOW_ALL_DOGS" | xargs) ]]
    then
        echo "No dogs available at this time."
    else
        echo "$SHOW_ALL_DOGS"
    fi
    VIEW_PETS 
}

SEARCH_PETS() {
    echo -e "\n~~~~ Search Pets ~~~~"
    echo -e "Enter a breed to search for (e.g., Tabby, Beagle):"
    read SEARCH_TERM

    # =========================================================================
    #  Flexible Search & Relational Linking
    # • Uses ILIKE for case-insensitive pattern matching on the search term.
    # • Uses INNER JOIN on pet_types to easily display the species name 
    #   alongside the individual pet's data.
    # =========================================================================
    SEARCH_RESULTS=$($PSQL "SELECT pet_types.name AS species, pets.name, pets.breed, pets.age FROM pets INNER JOIN pet_types ON pets.type_id = pet_types.type_id WHERE pets.breed ILIKE '%$SEARCH_TERM%' AND pets.adoption_status = 'Available'")
    
    if [[ -z $(echo "$SEARCH_RESULTS" | xargs) ]]
    then
        echo -e "\nNo available pets match that breed. Please try another search."
    else
        echo -e "\n--- Match Found ---"
        echo "$SEARCH_RESULTS"
    fi
    USER_MENU
}


VIEW_STATISTICS() {
    echo -e "\n~~~~ Shelter Adoption Statistics ~~~~"
    echo -e "Total adoptions by species:"
    
    # =========================================================================
    #  Statistical Dashboard (Advanced Data Retrieval)
    # • Uses LEFT JOIN to ensure EVERY species appears on the dashboard.
    # • Prevents species with 0 adoptions from disappearing.
    # • Uses COUNT() aggregate function to accurately tally transactions.
    # =========================================================================
    STATS=$($PSQL "SELECT pet_types.name, COUNT(adoptions.adoption_id) AS total_adoptions FROM pet_types LEFT JOIN pets ON pet_types.type_id = pets.type_id LEFT JOIN adoptions ON pets.pet_id = adoptions.pet_id GROUP BY pet_types.name")
    
    echo "$STATS"
    USER_MENU
}

VIEW_ADOPTION_HISTORY() {
    echo -e "\n~~~~ Your Adoption History ~~~~"
    
    # =========================================================================
    # Personalized Records (Strict Linking)
    # • Uses INNER JOIN linking 'adoptions' and 'pets'.
    # • Strict filtering guarantees it only returns successful matches 
    #   for the currently logged-in user.
    # =========================================================================
    HISTORY=$($PSQL "SELECT pets.name, pets.breed, adoptions.adoption_date FROM adoptions INNER JOIN pets ON adoptions.pet_id = pets.pet_id WHERE adoptions.username = '$USERNAME'")
    
    if [[ -z $(echo "$HISTORY" | xargs) ]]
    then
        echo "You haven't adopted any pets yet."
    else
        echo "$HISTORY"
    fi
    USER_MENU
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

CHANGE_PASSWORD() {
    echo -e "\nPlease enter your old password for $USERNAME:"
    read -s OLD_PASSWORD 

    REAL_PASSWORD=$($PSQL "SELECT password FROM users WHERE username = '$USERNAME'")
    
    if [[ "$OLD_PASSWORD" != "$(echo "$REAL_PASSWORD" | xargs)" ]]
    then
        echo -e "\nIncorrect current password. Please try again."
        CHANGE_PASSWORD
    else
        echo -e "\nEnter your new password:"
        read -s NEW_PASSWORD
        UPDATE_RESULT=$($PSQL "UPDATE users SET password = '$NEW_PASSWORD' WHERE username = '$USERNAME'")
        echo -e "\nPassword updated successfully."
        ACCOUNT_SETTINGS
    fi
}

UPDATE_PHONENUMBER() {
    echo -e "\nPlease enter your current phone number for $USERNAME:"
    read OLD_PHONENUMBER 

    REAL_PHONENUMBER=$($PSQL "SELECT phone FROM users WHERE username = '$USERNAME'")
    
    if [[ "$OLD_PHONENUMBER" != "$(echo "$REAL_PHONENUMBER" | xargs)" ]]
    then
        echo -e "\nIncorrect current phone number. Please try again."
        UPDATE_PHONENUMBER
    else
        echo -e "\nEnter your new phone number:"
        read NEW_PHONENUMBER
        UPDATE_RESULT=$($PSQL "UPDATE users SET phone = '$NEW_PHONENUMBER' WHERE username = '$USERNAME'")
        echo -e "\nPhone number updated successfully."
        ACCOUNT_SETTINGS
    fi
}

UPDATE_EMAIL() {
    echo -e "\nPlease enter your current email address for $USERNAME:"
    read OLD_EMAIL 

    REAL_EMAIL=$($PSQL "SELECT email FROM users WHERE username = '$USERNAME'")
    
    if [[ "$OLD_EMAIL" != "$(echo "$REAL_EMAIL" | xargs)" ]]
    then
        echo -e "\nIncorrect current email address. Please try again."
        UPDATE_EMAIL
    else
        echo -e "\nEnter your new email address:"
        read NEW_EMAIL
        UPDATE_RESULT=$($PSQL "UPDATE users SET email = '$NEW_EMAIL' WHERE username = '$USERNAME'")
        echo -e "\nEmail address updated successfully." 
        ACCOUNT_SETTINGS
    fi
}

DELETE_ACCOUNT() {
    echo -e "\nThis change is permanent and cannot be undone. Are you sure you wish to continue?"
    echo -e "1) Yes"
    echo -e "2) No"
    read CONFIRMATION

    case $CONFIRMATION in
        1) CONFIRM_DELETE ;;
        2) ACCOUNT_SETTINGS ;;
        *) echo -e "Invalid choice. Please try again." ; DELETE_ACCOUNT ;;
    esac
}

CONFIRM_DELETE () {
    echo -e "\nAccount deletion started."
    echo -e "Please enter your username:"
    read CONFIRM_USERNAME
    echo -e "Please enter your password:"
    read -s CONFIRM_PASSWORD

    FIND_USER=$($PSQL "SELECT username FROM users WHERE username='$CONFIRM_USERNAME' AND password='$CONFIRM_PASSWORD'")

    if [[ -z $(echo "$FIND_USER" | xargs) ]]
    then
        echo -e "\nInvalid credentials. Please try again."
        CONFIRM_DELETE
    else
        echo -e "\nCredentials located. Deleting account...."
        DELETE_THE_ACCOUNT=$($PSQL "DELETE FROM users WHERE username='$CONFIRM_USERNAME'")
        echo -e "\nAccount removal successful."
        CREATE_LOGIN
    fi
}

ADOPT_PET() {
    echo -e "\n~~~~ Pet Adoption ~~~~"
    echo -e "\nWhat type of pet are you interested in adopting?"
    echo -e "1) Cat"
    echo -e "2) Dog"
    echo -e "3) Return"
    echo -e "4) Exit"
    read ADOPT_PET_SELECTION

    case $ADOPT_PET_SELECTION in
        1) ADOPT_CAT ;;
        2) ADOPT_DOG ;;
        3) USER_MENU ;;
        4) exit ;;
        *) echo -e "Invalid selection. Please try again."; ADOPT_PET ;;
    esac
}

ADOPT_CAT() {
    echo -e "\n~~~~ Cats available for adoption ~~~~"
    SHOW_ALL_CATS=$($PSQL "SELECT name, age, gender, breed FROM pets WHERE type_id = 1 AND adoption_status = 'Available'")
    echo "$SHOW_ALL_CATS"

    echo -e "\nPlease enter the name of the cat you would like to adopt:"
    read CAT_NAME
    
    PET_ID=$($PSQL "SELECT pet_id FROM pets WHERE name='$CAT_NAME' AND type_id = 1 AND adoption_status = 'Available'")
    PET_ID=$(echo "$PET_ID" | xargs)
    
    if [[ -z $PET_ID ]]
    then
        echo -e "\nNo cat by that name available. Please try again."
        ADOPT_CAT
    else
        echo -e "\nCongratulations on your new cat, $CAT_NAME! We will contact you with next steps."
        
        # =========================================================================
        # Transaction Blocks & Triggers
        # • Currently uses BEGIN/COMMIT Transactions for data integrity so status update
        #   and log insertion succeed or fail together.
        # • Scaling Next Step: Implement an AFTER INSERT Trigger on 'adoptions'
        #   to automate the pet status UPDATE at the database layer.
        # =========================================================================
        $PSQL "BEGIN; UPDATE pets SET adoption_status = 'Adopted' WHERE pet_id = $PET_ID; INSERT INTO adoptions (username, pet_id) VALUES ('$USERNAME', $PET_ID); COMMIT;" > /dev/null
        USER_MENU
    fi
}

ADOPT_DOG() {
    echo -e "\n~~~~ Dogs available for adoption ~~~~"
    SHOW_ALL_DOGS=$($PSQL "SELECT name, age, gender, breed FROM pets WHERE type_id = 2 AND adoption_status = 'Available'")
    echo "$SHOW_ALL_DOGS"

    echo -e "\nPlease enter the name of the dog you would like to adopt:"
    read DOG_NAME
    
    PET_ID=$($PSQL "SELECT pet_id FROM pets WHERE name='$DOG_NAME' AND type_id = 2 AND adoption_status = 'Available'")
    PET_ID=$(echo "$PET_ID" | xargs)
    
    if [[ -z $PET_ID ]]
    then
        echo -e "\nNo dog by that name available. Please try again."
        ADOPT_DOG
    else
        echo -e "\nCongratulations on your new dog, $DOG_NAME! We will contact you with next steps."
        $PSQL "BEGIN; UPDATE pets SET adoption_status = 'Adopted' WHERE pet_id = $PET_ID; INSERT INTO adoptions (username, pet_id) VALUES ('$USERNAME', $PET_ID); COMMIT;" > /dev/null
        USER_MENU
    fi
}

# =========================================================================
#  Future Enhancements (Advanced Logic)
# • CURSORS: Can be employed via PL/pgSQL for batch processing (such as 
#   iterating through inventory to identify pets housed over 90 days 
#   and dynamically applying a "long-timer" adoption discount).
# • ADVANCED AGGREGATIONS: Generate financial reports by grouping 
#   adoptions by month, calculating fees with SUM(), and applying a 
#   HAVING clause to filter for months that met financial goals.
# =========================================================================

CREATE_LOGIN