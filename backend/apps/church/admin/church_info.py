from django.contrib import admin
from django.http import HttpRequest

from ..models import ChurchInfo, ChurchInfoTranslation
from .mixins import LocalizedAdminMixin, TranslationInlineBase


class ChurchInfoTranslationInline(TranslationInlineBase):
    model = ChurchInfoTranslation
    fields = (
        'language',
        'tagline',
        'subtitle',
        'about_summary',
        'mission_statement',
        'pastors_bio',
        'directions_note',
        'esl_course_info',
        'giving_info',
    )


@admin.register(ChurchInfo)
class ChurchInfoAdmin(LocalizedAdminMixin, admin.ModelAdmin):
    list_display = (
        'church_name',
        'pastors_name',
        'sunday_worship_time',
        'wednesday_bible_study_time',
        'display_languages',
        'updated_at',
    )
    readonly_fields = ('uuid', 'created_at', 'updated_at')
    inlines = (ChurchInfoTranslationInline,)

    def has_add_permission(self, request: HttpRequest) -> bool:
        # جلوگیری از ساخت رکورد دوم در رابط کاربری ادمین (علاوه بر قید دیتابیس)
        if ChurchInfo.objects.exists():
            return False
        return super().has_add_permission(request)

    def has_delete_permission(self, request: HttpRequest, obj: ChurchInfo | None = None) -> bool:
        return False
