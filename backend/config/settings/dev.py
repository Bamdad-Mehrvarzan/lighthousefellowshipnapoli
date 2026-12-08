from .base import *


DEBUG = True

ALLOWED_HOSTS = ('*',)

ADMINS = ()

ROOT_URLCONF = 'config.urls.dev'
API_URLCONF = 'config.urls.api.dev'





SECURE_PROXY_SSL_HEADER = None



############
# SESSIONS #
############

# Age of cookie, in seconds (1 week).
SESSION_COOKIE_AGE = 60 * 60 * 24 * 7 * 1
# Whether the session cookie should be secure (https:// only).
SESSION_COOKIE_SECURE = False
# The path of the session cookie.
SESSION_COOKIE_PATH = "/"  #swagger?
# Whether a user's session cookie expires when the web browser is closed.
SESSION_EXPIRE_AT_BROWSER_CLOSE = False


########
# CSRF #
########

CSRF_COOKIE_SECURE = False
CSRF_TRUSTED_ORIGINS = []




# LOGGING = {
#     "version": 1,
#     "disable_existing_loggers": False,
#     "handlers": {
#         "console": {
#             "class": "logging.StreamHandler",
#         },
#     },
#     "loggers": {
#         "django.db.backends": {
#             "handlers": ["console"],
#             "level": "DEBUG",
#         },
#     },
# }
