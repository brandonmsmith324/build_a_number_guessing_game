#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"


  # Enter Username
  echo "Enter your username:"
  read USER_NAME
  
  ENTERED_NAME=$($PSQL "SELECT * FROM users WHERE username = '$USER_NAME';" | sed 's/ //g')
# If user not found
    if [[ -z $ENTERED_NAME ]]
    then
      echo "Welcome, $USER_NAME! It looks like this is your first time here."
      INSERT_NEW_USER=$($PSQL "INSERT INTO users(username, games_played, best_game) VALUES('$USER_NAME', 0, 0);")

# If existing user
    else
      TOTAL_GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE username='$USER_NAME';")
      BEST_GAME_RESULT=$($PSQL "SELECT best_game FROM users where username='$USER_NAME';")
      echo "Welcome back, $USER_NAME! You have played $TOTAL_GAMES_PLAYED games, and your best game took $BEST_GAME_RESULT guesses."
    fi



  # Generate number
  SECRET_NUMBER=$(( RANDOM % 1000 + 1))
  NUMBER_OF_GUESSES=0
  TOTAL_GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE username='$USER_NAME';")


  # Guess Secret Number
  echo "Guess the secret number between 1 and 1000:"
  until [[ $GUESS == $SECRET_NUMBER ]] 
  do
    read GUESS
    # If input is not an integer
    if [[ $GUESS =~ [^0-9] ]]
      then
        echo "That is not an integer, guess again:"
    else
      ((NUMBER_OF_GUESSES++))
      # If generated number is higher
      if [[ $GUESS -lt $SECRET_NUMBER ]]
        then
          echo "It's higher than that, guess again:"
      # If generated number is lower
      elif [[ $GUESS -gt $SECRET_NUMBER ]]
        then
          echo "It's lower than that, guess again:"
      fi
    fi
  done
  
  # If input is correct
(( TOTAL_GAMES_PLAYED++ ))

EXISTING_BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username='$USER_NAME';")
if [[ $EXISTING_BEST_GAME == 0 || $EXISTING_BEST_GAME -gt $NUMBER_OF_GUESSES ]]
  then
    UPDATE_BEST_GAME=$($PSQL "UPDATE users SET best_game = $NUMBER_OF_GUESSES WHERE username = '$USER_NAME';")
fi

USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USER_NAME';")
UPDATE_GAMES_PLAYED=$($PSQL "UPDATE users SET games_played = $TOTAL_GAMES_PLAYED WHERE username = '$USER_NAME';")
echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
