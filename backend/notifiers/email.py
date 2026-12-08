from email.headerregistry import Address
from django.core.mail import EmailMultiAlternatives


# estefade az email service amazon ba damaneye khodam

# def email_user(email, subject, message, from_email=None, **kwargs):
#     """Send an email to this user."""
#     send_mail(subject, message, from_email, (email,), **kwargs)


# marboot be yek api nabayad bash , chon task has?

import logging
from django.conf import settings
from django.core.mail import send_mail

import secrets

logger = logging.getLogger(__name__)

# ba send_mail moghayse shavad

def send_verification_email(email: str, /) -> bool:
    """
    ارسال ایمیل تایید به کاربر و برگرداندن وضعیت موفقیت.
    """

    verification_code = ''.join(secrets.choice('0123456789') for _ in range(6))


    #fail_silently=False,
    #count?

    recipient = Address(addr_spec=email)

    email: EmailMultiAlternatives = EmailMultiAlternatives(
        subject='Email Verification for Activation',
        body=f'Verification Code : {verification_code}',
        from_email=None,
        to=(recipient,),
        # reply_to=['support@example.com'],
        # headers={"List-Unsubscribe": "<mailto:unsubscribe@example.com>"},
    )
    # email.attach_alternative("<p>فاکتور شما به این ایمیل <b>پیوست</b> شده است.</p>", "text/html")
    # email.attach_file("/path/to/invoice.pdf")

    # email.send(using="support")
    email.send(using='deault')

