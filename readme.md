#Включим внешние хранилища 
#Попробуем путь /app/www/public
docker exec nextcloud bash -c "cd /app/www/public && sudo -u abc php occ app:enable files_external"
