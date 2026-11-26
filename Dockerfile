FROM node:24-alpine AS build
WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

FROM python:3.14

WORKDIR /app

COPY requirements.txt .
RUN pip install -r requirements.txt

COPY . .

COPY --from=build /app/backend/static/css /app/backend/static/css
COPY --from=build /app/backend/static/djangocms_text/css /app/backend/static/djangocms_text/css
COPY --from=build /app/backend/static/js /app/backend/static/js

RUN python manage.py collectstatic --noinput

CMD uwsgi --http=0.0.0.0:80 --module=backend.wsgi --enable-threads --disable-write-exception
