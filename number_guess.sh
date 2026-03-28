#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=postgres -t --no-align -c"

GAME() {
  USER_ID=$1
  NUMBER_OF_GUESSES=0
  RANDOM_NUM=$(( ($RANDOM%1000) + 1 ))
  echo "Guess the secret number between 1 and 1000:"
  read GUESSED_NUMBER
  ((NUMBER_OF_GUESSES++))
  while [[ ! $GUESSED_NUMBER =~ ^[0-9]+$ ]]
  do 
    echo "That is not an integer, guess again:"
    read GUESSED_NUMBER
    ((NUMBER_OF_GUESSES++))
  done
  while [[ $RANDOM_NUM != $GUESSED_NUMBER ]]
  do
    if [[ ! $GUESSED_NUMBER =~ ^[0-9]+$ ]]
    then
      echo "That is not an integer, guess again:"
    fi
    if [[ $RANDOM_NUM -lt $GUESSED_NUMBER ]]
    then
      echo "It's lower than that, guess again:"
    fi
    if [[ $RANDOM_NUM -gt $GUESSED_NUMBER ]]
    then 
      echo "It's higher than that, guess again:"
    fi
    read GUESSED_NUMBER
    ((NUMBER_OF_GUESSES++))
  done
  echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $RANDOM_NUM. Nice job!"
  RESULT=$($PSQL "insert into games(user_id, number_of_guesses) values('$USER_ID', $NUMBER_OF_GUESSES)")
}

echo "Enter your username:"
read USER_NAME
#check username present or not in users table
RESULT=$($PSQL "select user_id from users where user_name = '$USER_NAME';")
#if not present
if [[ -z $RESULT ]]
then
  echo Welcome, $USER_NAME! It looks like this is your first time here.
  USER_ID=$($PSQL "insert into users(user_name) values('$USER_NAME') returning user_id")
  GAME $USER_ID
else
  RESULT=$($PSQL "select user_id, user_name, count(*) as games_played, min(number_of_guesses) as best_game_guesses from users left join games using(user_id) group by user_id;" )
  IFS='|' read USER_ID USER_NAME GAMES_PLAYED BEST_GAME_GUESSES <<< $RESULT
  echo "Welcome back, $USER_NAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME_GUESSES guesses."
  GAME $USER_ID
fi

