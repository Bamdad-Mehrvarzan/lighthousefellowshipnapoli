import jwt
from jwt import PyJWKClient
from django.conf import settings
from django.db import transaction
from django.utils import timezone
from rest_framework.exceptions import ValidationError

from ...models import SocialAccount, User

APPLE_JWKS_URL = 'https://appleid.apple.com/auth/keys'
APPLE_ISSUER = 'https://appleid.apple.com'

# این شیء را بیرون از تابع می‌سازیم تا کلیدهای عمومی اپل در حافظه کش شوند
# و در هر درخواست لاگین دوباره از سرور اپل دانلود نشوند.
apple_jwk_client = PyJWKClient(
    APPLE_JWKS_URL,
    cache_jwk_set=True,
    lifespan=3600,  # کش برای ۱ ساعت
)


def verify_apple_id_token(token: str) -> dict:
    """اعتبارسنجی امضا، انقضا، issuer و audience توکن اپل."""
    try:
        signing_key = apple_jwk_client.get_signing_key_from_jwt(token)
        payload = jwt.decode(
            token,
            signing_key.key,
            algorithms=['RS256'],
            audience=settings.APPLE_ALLOWED_CLIENT_IDS,
            issuer=APPLE_ISSUER,
        )
    except (jwt.PyJWTError, Exception):
        raise ValidationError({'id_token': 'Invalid or expired Apple token.'})

    if not payload.get('sub'):
        raise ValidationError({'id_token': 'Apple token is missing subject.'})

    return payload


@transaction.atomic
def login_or_register_with_apple(
    token: str,
    first_name: str = '',
    last_name: str = '',
) -> tuple[User, bool]:
    """
    خروجی: (user, is_new_user)
    """
    payload = verify_apple_id_token(token)
    apple_sub = payload['sub']

    # ۱. دفعات بعدی: پیدا کردن مستقیم کاربر از روی sub
    # (حتی اگر اپل در دفعات بعد ایمیل نفرستد، اینجا کاربر مستقیم پیدا می‌شود)
    social_account = (
        SocialAccount.objects
        .select_related('user')
        .filter(provider=SocialAccount.Provider.APPLE, provider_user_id=apple_sub)
        .first()
    )
    if social_account:
        return social_account.user, False

    # برای اولین ورود (ثبت‌نام یا لینک کردن اکانت)، داشتن ایمیل تاییدشده الزامی است
    raw_email = payload.get('email')
    email_verified = payload.get('email_verified') in (True, 'true')

    if not raw_email or not email_verified:
        raise ValidationError({'id_token': 'Apple account email is missing or not verified.'})

    email = raw_email.strip().lower()

    # ۲. دفعه اول با اپل، ولی ایمیل از قبل در جدول User وجود دارد
    user = User.objects.filter(email=email).first()
    is_new_user = False

    if user:
        if not user.is_email_verified:
            user.email_verified_at = timezone.now()
            user.is_active = True
            user.save(update_fields=['email_verified_at', 'is_active'])
    else:
        # ۳. کاربر کاملاً جدید
        user = User(
            email=email,
            first_name=first_name.strip()[:150],
            last_name=last_name.strip()[:150],
            is_active=True,
            email_verified_at=timezone.now(),
            signup_method=User.SignupMethod.APPLE,
        )
        user.set_unusable_password()
        user.save()
        is_new_user = True

    SocialAccount.objects.create(
        user=user,
        provider=SocialAccount.Provider.APPLE,
        provider_user_id=apple_sub,
    )
    return user, is_new_user
