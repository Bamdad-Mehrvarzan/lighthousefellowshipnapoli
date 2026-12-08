from django.contrib import admin, messages
from django.db.models import QuerySet
from django.http import HttpRequest
from django.utils.translation import gettext_lazy as _

from ..models import PushAnnouncement, PushAnnouncementTranslation
from ..services import dispatch_push_announcement
from .mixins import LocalizedAdminMixin, TranslationInlineBase


class PushAnnouncementTranslationInline(TranslationInlineBase):
    model = PushAnnouncementTranslation
    fields = ('language', 'title', 'body')


@admin.register(PushAnnouncement)
class PushAnnouncementAdmin(LocalizedAdminMixin, admin.ModelAdmin):
    list_display = (
        'display_title',
        'status',
        'target_screen',
        'display_languages',
        'sent_at',
        'created_at',
    )
    list_filter = ('status', 'target_screen', 'created_at')
    readonly_fields = ('uuid', 'status', 'sent_at', 'delivery_report', 'created_at', 'updated_at')
    inlines = (PushAnnouncementTranslationInline,)
    actions = ('send_push_notifications',)

    @admin.action(description=_('Send selected announcements via Push Notification (FCM)'))
    def send_push_notifications(
        self,
        request: HttpRequest,
        queryset: QuerySet[PushAnnouncement],
    ) -> None:
        for announcement in queryset:
            result = dispatch_push_announcement(announcement.pk)
            if result.dispatched:
                self.message_user(
                    request,
                    f'Announcement #{announcement.pk}: {result.message}',
                    level=messages.SUCCESS,
                )
            else:
                self.message_user(
                    request,
                    f'Announcement #{announcement.pk}: {result.message}',
                    level=messages.WARNING,
                )
