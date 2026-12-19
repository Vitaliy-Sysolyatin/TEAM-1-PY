# TEAM-1-PY

Дипломный проект первой команды школы PFLB, поток 06. Пишем на Python автотесты для полигона PL. В браузере работаем через Playwright, к API обращаемся через Requests, данные в PostgreSQL проверяем через psycopg.

В репозитории пока только каркас. Без тестов pytest завершится с кодом 5. Когда они появятся, проверить список без запуска можно командой `python -m pytest --collect-only -q`.

## Первый запуск

Проверяли на Python 3.12. Клонируем проект и создаём виртуальное окружение.

~~~bash
git clone https://github.com/Vitaliy-Sysolyatin/TEAM-1-PY.git
cd TEAM-1-PY
python -m venv .venv
~~~

В PowerShell активируем окружение и копируем настройки.

~~~powershell
.\.venv\Scripts\Activate.ps1
Copy-Item .env.example .env
~~~

Для Linux и macOS команды немного отличаются.

~~~bash
source .venv/bin/activate
cp .env.example .env
~~~

Заполняем `.env` по закрепу в чате команды. В `UI_URL` указываем адрес сайта, в `API_URL` — базовый адрес API того же окружения без пути к Swagger. В базу ходим только на чтение. Файл `.env` в Git не добавляем.

~~~bash
python -m pip install -r requirements.txt
python -m playwright install chromium firefox webkit
~~~

Если работаем только с API или БД, установку браузеров можно пропустить.

## Как работаем с ветками

**Своя ветка → develop → main.** В `develop` собираем изменения всей команды. В `main` переносим проверенную версию перед показом или защитой. Прямой push в обе ветки закрыт. Для PR в `main` проверка `Only develop into main` принимает только ветку `develop` из этого репозитория.

Если своей ветки ещё нет, создаём её от свежей `develop`. Вместо `ivan` подставляем своё имя латиницей.

~~~bash
git fetch origin
git switch --no-track -c ivan origin/develop
git push -u origin ivan
~~~

Если ветка уже есть на GitHub, после клонирования переключаемся на неё, например `git switch vitaliy`.

Перед новой задачей переключаемся на свою ветку, сохраняем незавершённые изменения и подтягиваем свежую `develop`.

~~~bash
git fetch origin
git pull --ff-only
git merge origin/develop
~~~

1. Проверяем свои сценарии, коммитим изменения и выполняем `git push`.
2. Открываем pull request из своей ветки в **`develop`**. На GitHub проверяем поле **base**. В описании пишем, что изменили и как проверили.
3. После ревью сливаем изменения в `develop`. Именную ветку оставляем для следующих задач.
4. На `develop` проверяем изменения вместе. Для кода запускаем общий набор и смотрим результаты Allure. При ошибках исправляем их через личные ветки. Когда всё в порядке, открываем отдельный [PR из develop в main](https://github.com/Vitaliy-Sysolyatin/TEAM-1-PY/compare/main...develop).

## Куда класть код

Допустим, проверяем заселение в дом. Через API создаём пользователя и свободный дом, в браузере заселяем пользователя, затем сверяем результат с БД.

- В `core/api/` пишем методы создания и удаления пользователя и дома.
- В `pages/` храним локаторы и действия на странице. Браузер и страницу берём из фикстур pytest-playwright.
- В `core/db/` пишем запросы для проверки данных.
- Сам сценарий кладём в `tests/integration/`. Для отдельных проверок есть `tests/ui/`, `tests/api/` и `tests/db/`.
- Настройки читаем через `required` из `config/settings.py`, например `required("API_URL")`.

Фикстуры кладём в ближайший `conftest.py`. Если создание пользователя нужно и в UI, и в API, выносим фикстуру в `tests/conftest.py`. После теста удаляем только то, что создали сами. Стенд общий.

## Как запускать

Команды выполняем из корня проекта с активным окружением. Если GNU Make не установлен, используем команды с `python`.

Файлы называем по схеме `test_<имя>_<сценарий>.py`, например `test_vitaliy_settle_user.py`. Так можно запустить все свои проверки одной командой, даже если они лежат в разных каталогах.

~~~bash
python -m pytest -k test_vitaliy_
~~~

| Что запускаем | Команда | Через Make |
| --- | --- | --- |
| Все тесты | `python -m pytest` | `make test` |
| UI | `python -m pytest tests/ui` | `make ui` |
| API | `python -m pytest tests/api` | `make api` |
| БД | `python -m pytest tests/db` | `make db` |
| Сквозные сценарии | `python -m pytest tests/integration` | `make integration` |
| Дымовые проверки | `python -m pytest -m smoke` | `make smoke` |
| Регрессия | `python -m pytest -m regression` | `make regression` |

Для последних двух наборов ставим на тесты `@pytest.mark.smoke` и `@pytest.mark.regression`. Один тест может входить в оба набора.

Для тестов с фикстурой `page` можно выбрать сразу три браузера и два параллельных процесса.

~~~bash
python -m pytest tests/ui --browser chromium --browser firefox --browser webkit -n 2
~~~

Для просмотра отчёта нужен [Allure CLI](https://allurereport.org/docs/install/). Чтобы не смешивать результаты, для следующего прогона меняем имя каталога в обеих командах.

~~~bash
python -m pytest --alluredir=allure-results/run-01
allure serve allure-results/run-01
~~~
