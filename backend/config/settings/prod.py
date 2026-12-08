from .base import *


DEBUG = False

ALLOWED_HOSTS = ()  # documen should be read - should be read from env? - www or redirect az webserver or ALB or APIGateway? - if It is behind proxy? - Internal IP? - chat with Gemini should be read

ADMINS = () # -> az document peykarbandi va test shavad (DEFAULT_LOGGING, va background ersale email)(ferestande kie , girande kie, aya khatarnak nist etelat az tarigh email ersal beshe !?)

ROOT_URLCONF = 'config.urls.prod'
API_URLCONF = 'config.urls.api.prod'


SECURE_PROXY_SSL_HEADER = ('HTTP_X_FORWARDED_PROTO', 'https')


############
# SESSIONS #
############

# Age of cookie, in seconds (1 hour).
SESSION_COOKIE_AGE = 60 * 60 * 1
# Whether the session cookie should be secure (https:// only).
SESSION_COOKIE_SECURE = True
# The path of the session cookie.
SESSION_COOKIE_PATH = f'/{DJANGO_ADMIN_SECRET_PATH}'  # because , sessions are only used in this projectAdmin, chand zabane bashe chi?
# Whether a user's session cookie expires when the web browser is closed.
SESSION_EXPIRE_AT_BROWSER_CLOSE = True


########
# CSRF #
########

CSRF_COOKIE_SECURE = True
CSRF_TRUSTED_ORIGINS = []  # should be checked



# ADMINS -> Baresi ke tebghe document  aya mishe dar Dev ham bashe ?
# - bayad override beshe oon Handler ke Async Ersal beshe
# - Default configuration
