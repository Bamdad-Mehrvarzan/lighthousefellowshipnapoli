from django.contrib import admin
from django.db.models import QuerySet
from django.http import HttpRequest
from django.utils.translation import gettext_lazy as _

from ..models import PrayerRequest


@admin.register(PrayerRequest)
class PrayerRequestAdmin(admin.ModelAdmin):
    list_display = (
        'display_requester',
        'status',
        'is_confidential',
        'submitted_language',
        'created_at',
    )
    list_filter = ('status', 'is_confidential', 'submitted_language', 'created_at')
    search_fields = ('requester_name', 'requester_email', 'request_text')
    readonly_fields = (
        'uuid',
        'requester_name',
        'requester_email',
        'request_text',
        'is_confidential',
        'submitted_language',
        'created_at',
        'updated_at',
    )
    actions = ('mark_as_prayed', 'mark_as_archived')

    @admin.display(description=_('Requester'))
    def display_requester(self, obj: PrayerRequest) -> str:
        return obj.requester_name or str(_('Anonymous'))

    @admin.action(description=_('Mark selected requests as Prayed For'))
    def mark_as_prayed(self, request: HttpRequest, queryset: QuerySet[PrayerRequest]) -> None:
        updated = queryset.update(status=PrayerRequest.Status.PRAYED)
        self.message_user(request, f'{updated} prayer request(s) marked as Prayed For.')

    @admin.action(description=_('Archive selected requests'))
    def mark_as_archived(self, request: HttpRequest, queryset: QuerySet[PrayerRequest]) -> None:
        updated = queryset.update(status=PrayerRequest.Status.ARCHIVED)
        self.message_user(request, f'{updated} prayer request(s) archived.')
    