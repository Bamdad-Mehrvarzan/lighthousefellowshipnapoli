from rest_framework.throttling import AnonRateThrottle


class PrayerRequestRateThrottle(AnonRateThrottle):
    scope = 'prayer_request'

    def get_rate(self) -> str:
        configured = self.THROTTLE_RATES.get(self.scope)
        return configured or '10/hour'
