====================================================
Разворачивание odoo сервера с помощью docker-compose
====================================================

Перед тем как начать
--------------------

- Устанавливаем git.
  Обычно через команду ``sudo apt-get install git``.

- Редактируем ``Dockerfile``.
  Поправляем версию Odoo, если требуется.

- Выставляем переменные окружения

.. code-block:: sh

   export ODOO_VERSION=20.0  # Используем его для выполнения каких-либо команд данной инструкции.
   export ODOO_DATABASE=mycompany  # название базы, в котором все будем устанавливать
   export ODOO_PORT=8069  # порт, на котором будет запущен odoo
   export LONGPOLLING_PORT=8072  # порт, на котором будет запущен longpolling

- Выставляем владельца на каталог backups:

.. code-block:: sh

   sudo chown 100:101 backups

- Генерируем конфиг-файлы (nginx.conf и docker-compose.yml):

.. code-block:: sh

   ./make_config.py

- Редактируем ``nginx.conf``.
  Напротив server_name перечисляем через домены, которые будут использоваться

- Редактируем ``odoo.conf``.
  Выставляем нужные параметры.
  Среди них:

  - список каталогов с модулями.
    Для ``server-tools`` каталог уже добавлен, а для остальных делаем по примеру.

  - ``admin_passwd``.
    Оставлять стандартным не рекомендую.

- В каталоге ``vendor`` клонируем репозитории с модулями.
  Среди обязательных это репозиторий с auto_backup.

.. code-block:: sh

   cd vendor
   git clone https://github.com/OCA/server-tools.git -b $ODOO_VERSION --single-branch --depth 1

Установка docker и docker-compose
---------------------------------

Для Debian подготовлен скрипт ``install_docker_debian.sh``.

Для других операционных систем надо смотреть тут https://docs.docker.com/engine/install/ и тут https://docs.docker.com/compose/install/

Установка nginx
---------------

Для Debian и Ubuntu подобных

.. code-block:: sh

   sudo apt-get install nginx


Установка certbot
-----------------

Не требуется, если у клиента есть свой сертификат и сам будет его обновлять.

.. code-block:: sh

   sudo apt-get install certbot python3-certbot-nginx

Настройка nginx
---------------

Есть готовый шаблон.

.. code-block:: sh

   sudo cp ./nginx.conf /etc/nginx/sites-available/nginx_odoo.conf
   sudo ln -s /etc/nginx/sites-available/nginx_odoo.conf /etc/nginx/sites-enabled/nginx_odoo.conf

Убеждаемся, что все правильно настроили:

.. code-block:: sh

   sudo nginx -t

Если на выводе будет что-то вроде "все ок", то продолжаем.
Если нет, то исправляем ошибки и после чего продолжаем.

.. code-block:: sh

   sudo service nginx restart

Привязка сертификата от Let's Encrypt
-------------------------------------

Выполняем команду ниже и отвечаем на вопросы

.. code-block:: sh

   sudo certbot

Разворачивание odoo
-------------------

В новой базе сразу устанавливаем ``auto_backup``

.. code-block:: sh

   sudo docker-compose run --rm web odoo -d $ODOO_DATABASE -i auto_backup --stop-after-init

Убеждаемся, что ошибок никаких не было.

Далее снова запускаем Odoo без привязки с консоли:

.. code-block:: sh

   sudo docker-compose up -d web

Открываем браузер, заходим в Odoo

- Логин: admin, пароль: admin
- Основное меню >> Settings >> Activate developer mode
- Основное меню >> Settings >> Technical >> Database Structure >> Automated Backups
- New
- Проверяем параметры резервного копирования:

  - **Folder**: ``/odoo/backups`` (должен совпадать с примонтированным каталогом ``./backups``)
  - **Backup Type**: ``zip`` (включает filestore) или ``pg_dump custom format``
  - При необходимости задаём срок хранения локальных копий (retention) в поле Days To Keep и параметры SFTP в поле Method (Local disk / Remote SFTP server)
- Technical >> Automation >> Scheduled Actions
- Открываем Backup Scheduler
- Нажимаем на "Run Manually"
- При успехе в каталоге backups будет создан дамп
- Поле Active должно иметь состояние "Включено"

Готово. Дальше уже устанавливаем нужные модули, настраиваем пользователей и прочее
