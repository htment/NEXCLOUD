cp config.php nextcloud/config/www/nextcloud/config

# Включим внешние хранилища 
# Попробуем путь /app/www/public
```
docker exec nextcloud bash -c "cd /app/www/public && sudo -u abc php occ app:enable files_external"
```
### Установка Preview Generator
```
docker exec -it nextcloud php /app/www/public/occ app:install previewgenerator
```
### Включение приложения
```
docker exec -it nextcloud php /app/www/public/occ app:enable previewgenerator
```
# Проверим список установленных приложений
```
docker exec -it nextcloud php /app/www/public/occ app:list
```
# Мониторим команды Redis в реальном времени
```
docker exec -it nextcloud-redis redis-cli monitor
```
 В другом окне выполните действия в Nextcloud (перейдите в фото)
 Должны увидеть команды типа GET, SET, EXPIRE