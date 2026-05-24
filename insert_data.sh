#!/bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Limpieza inicial estricta
echo $($PSQL "TRUNCATE games, teams;")

# Leer el archivo CSV saltándose la cabecera de forma nativa con Bash
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  # Ignorar la primera línea de títulos
  if [[ $YEAR != "year" ]]
  then
    # --- MANEJO DEL GANADOR ---
    # Intentar obtener el ID directamente
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER';")
    
    # Si no existe, se inserta y se recupera el nuevo ID
    if [[ -z $WINNER_ID ]]
    then
      INSERT_WINNER_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$WINNER');")
      WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER';")
    fi

    # --- MANEJO DEL OPONENTE ---
    # Intentar obtener el ID directamente
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT';")
    
    # Si no existe, se inserta y se recupera el nuevo ID
    if [[ -z $OPPONENT_ID ]]
    then
      INSERT_OPPONENT_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$OPPONENT');")
      OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT';")
    fi

    # --- INSERCIÓN DEL JUEGO ---
    # Insertar la fila correspondiente cruzando las IDs correctas
    INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS);")
  fi
done