from datetime import timedelta
import uuid
from unittest.mock import patch

from django.core.cache import cache
from django.core.management import call_command
from django.test import TestCase, override_settings
from django.utils import timezone
from rest_framework import status
from rest_framework.test import APIClient

from apps.church.models import (
    Event,
    EventTranslation,
    PrayerRequest,
    PushAnnouncement,
    PushAnnouncementTranslation,
    SermonNoteTemplate,
)
from apps.church.services import (
    dispatch_push_announcement,
    parse_sermon_note_points,
    validate_points_markup,
    FirebaseStatus,
)


class SermonNotesParserTests(TestCase):
    def test_parses_multiple_blanks_and_text_segments(self) -> None:
        markup = 'Faith is [trusting] when we cannot [see].\nStay faithful.'
        points = parse_sermon_note_points(markup)

        self.assertEqual(len(points), 2)
        self.assertEqual(points[0].order, 1)
        self.assertEqual(
            points[0].segments,
            (
                {'type': 'text', 'value': 'Faith is '},
                {'type': 'blank', 'blank_id': 'p1_b1', 'answer': 'trusting', 'hint_length': 8},
                {'type': 'text', 'value': ' when we cannot '},
                {'type': 'blank', 'blank_id': 'p1_b2', 'answer': 'see', 'hint_length': 3},
                {'type': 'text', 'value': '.'},
            ),
        )
        self.assertEqual(points[1].segments, ({'type': 'text', 'value': 'Stay faithful.'},))

    def test_rejects_malformed_brackets(self) -> None:
        self.assertTrue(validate_points_markup('Unclosed [bracket'))
        self.assertTrue(validate_points_markup('Unmatched ] bracket'))
        self.assertTrue(validate_points_markup('Empty [] blank'))
        self.assertTrue(validate_points_markup('Nested [[word]]'))
        self.assertEqual(validate_points_markup('Valid [word] point.'), [])


class ChurchAPITests(TestCase):
    @classmethod
    def setUpTestData(cls) -> None:
        call_command('seed_church_data')

    def setUp(self) -> None:
        cache.clear()
        self.client = APIClient()

    def test_home_endpoint_multilingual_public_access(self) -> None:
        for lang, expected_tagline in (
            ('en', 'A place to belong'),
            ('it', 'Un luogo a cui appartenere'),
            ('fr', 'Un lieu où vous avez votre place'),
            ('es', 'Un lugar al cual pertenecer'),
        ):
            response = self.client.get(f'/{lang}/api/church/home/')
            self.assertEqual(response.status_code, status.HTTP_200_OK)
            data = response.json()
            self.assertEqual(data['language'], lang)
            self.assertEqual(data['church_info']['tagline'], expected_tagline)
            self.assertIsInstance(data['church_info']['latitude'], float)
            self.assertGreaterEqual(len(data['upcoming_events']), 1)
            self.assertIsNotNone(data['today_devotional'])
            self.assertIsNotNone(data['latest_sermon_note'])

    def test_church_info_returns_all_16_fundamental_truths(self) -> None:
        response = self.client.get('/it/api/church/info/')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        data = response.json()
        self.assertEqual(len(data['core_beliefs']), 16)
        self.assertEqual(data['core_beliefs'][0]['order'], 1)
        self.assertEqual(data['core_beliefs'][0]['resolved_language'], 'it')

    def test_event_fallback_to_english_when_translation_missing(self) -> None:
        event = Event.objects.create(
            category=Event.Category.COMMUNITY,
            starts_at=timezone.now() + timedelta(days=5),
            is_published=True,
        )
        EventTranslation.objects.create(
            event=event,
            language='en',
            title='English Only Gathering',
            short_description='Fallback test.',
        )

        response = self.client.get(f'/es/api/church/events/{event.uuid}/')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        data = response.json()
        self.assertEqual(data['title'], 'English Only Gathering')
        self.assertEqual(data['resolved_language'], 'en')

    def test_events_validation_and_not_found_envelope(self) -> None:
        bad_resp = self.client.get('/en/api/church/events/?category=invalid')
        self.assertEqual(bad_resp.status_code, status.HTTP_422_UNPROCESSABLE_ENTITY)
        self.assertEqual(bad_resp.json()['error']['code'], 'validation_error')
        self.assertIn('category', bad_resp.json()['error']['fields'])

        not_found = self.client.get(f'/en/api/church/events/{uuid.uuid4()}/')
        self.assertEqual(not_found.status_code, status.HTTP_404_NOT_FOUND)
        self.assertEqual(not_found.json()['error']['code'], 'not_found')

    def test_sermon_note_detail_returns_parsed_blanks(self) -> None:
        template = SermonNoteTemplate.objects.first()
        assert template is not None

        response = self.client.get(f'/fr/api/church/sermon-notes/{template.uuid}/')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        data = response.json()
        self.assertEqual(data['resolved_language'], 'fr')
        self.assertGreaterEqual(len(data['points']), 3)
        blank_segments = [
            seg
            for pt in data['points']
            for seg in pt['segments']
            if seg['type'] == 'blank'
        ]
        self.assertGreaterEqual(len(blank_segments), 3)
        self.assertEqual(blank_segments[0]['blank_id'], 'p1_b1')

    def test_prayer_request_creation_and_validation(self) -> None:
        invalid_resp = self.client.post(
            '/en/api/church/prayer-requests/',
            data={'request_text': 'hi'},
            format='json',
        )
        self.assertEqual(invalid_resp.status_code, status.HTTP_422_UNPROCESSABLE_ENTITY)
        self.assertEqual(invalid_resp.json()['error']['code'], 'validation_error')

        valid_resp = self.client.post(
            '/it/api/church/prayer-requests/',
            data={
                'requester_name': 'Marco',
                'request_text': 'Please pray for peace and wisdom for my family.',
                'is_confidential': True,
            },
            format='json',
        )
        self.assertEqual(valid_resp.status_code, status.HTTP_201_CREATED)
        created = PrayerRequest.objects.get(uuid=valid_resp.json()['uuid'])
        self.assertEqual(created.submitted_language, 'it')

    @override_settings(FIREBASE_SERVICE_ACCOUNT_KEY_PATH='', FIREBASE_SERVICE_ACCOUNT_KEY_JSON='')
    def test_push_notification_safe_initialization_without_credentials(self) -> None:
        ann = PushAnnouncement.objects.create()
        PushAnnouncementTranslation.objects.create(
            announcement=ann,
            language='en',
            title='Sunday Reminder',
            body='See you at 10:30 AM!',
        )
        result = dispatch_push_announcement(ann.pk)
        self.assertFalse(result.dispatched)
        self.assertEqual(result.status, PushAnnouncement.Status.DRAFT)

    @patch('apps.church.services.push_notifications.messaging.send', return_value='msg-retry-ok')
    @patch(
        'apps.church.services.push_notifications.ensure_firebase_initialized',
        return_value=FirebaseStatus(is_configured=True, reason='Mocked'),
    )
    def test_push_partial_failure_retry_skips_already_sent_languages(
        self,
        _mock_init,
        mock_send,
    ) -> None:
        ann = PushAnnouncement.objects.create(
            status=PushAnnouncement.Status.PARTIAL_FAILURE,
            delivery_report={
                'en': {'topic': 'announcements_en', 'status': 'sent', 'message_id': 'old-en'},
                'it': {'topic': 'announcements_it', 'status': 'sent', 'message_id': 'old-it'},
                'fr': {'topic': 'announcements_fr', 'status': 'failed', 'error': 'timeout'},
                'es': {'topic': 'announcements_es', 'status': 'failed', 'error': 'timeout'},
            },
        )
        PushAnnouncementTranslation.objects.create(
            announcement=ann,
            language='en',
            title='Sunday Reminder',
            body='See you at 10:30 AM!',
        )

        result = dispatch_push_announcement(ann.pk)
        ann.refresh_from_db()

        self.assertTrue(result.dispatched)
        self.assertEqual(ann.status, PushAnnouncement.Status.SENT)
        # فقط برای fr و es باید ارسال انجام شده باشد (نه برای en و it)
        self.assertEqual(mock_send.call_count, 2)
        self.assertEqual(ann.delivery_report['en']['message_id'], 'old-en')
        self.assertEqual(ann.delivery_report['fr']['status'], 'sent')
