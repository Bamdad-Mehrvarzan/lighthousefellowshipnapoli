from typing import Any

from django.http import Http404
from rest_framework import status
from rest_framework.exceptions import APIException, Throttled, ValidationError
from rest_framework.response import Response
from rest_framework.views import exception_handler as drf_exception_handler


def build_error_response(
    *,
    code: str,
    message: str,
    http_status: int,
    fields: dict[str, list[str]] | None = None,
) -> Response:
    payload: dict[str, Any] = {
        'error': {
            'code': code,
            'message': message,
        }
    }
    if fields:
        payload['error']['fields'] = fields
    return Response(payload, status=http_status)


def _normalize_validation_errors(data: Any) -> dict[str, list[str]]:
    if isinstance(data, dict):
        normalized: dict[str, list[str]] = {}
        for key, value in data.items():
            if isinstance(value, list):
                normalized[str(key)] = [str(item) for item in value]
            else:
                normalized[str(key)] = [str(value)]
        return normalized
    if isinstance(data, list):
        return {'non_field_errors': [str(item) for item in data]}
    return {'non_field_errors': [str(data)]}


def church_exception_handler(exc: Exception, context: dict[str, Any]) -> Response | None:
    response = drf_exception_handler(exc, context)
    if response is None:
        return None

    if isinstance(exc, ValidationError):
        return build_error_response(
            code='validation_error',
            message='The submitted data is invalid.',
            http_status=status.HTTP_422_UNPROCESSABLE_ENTITY,
            fields=_normalize_validation_errors(response.data),
        )

    if isinstance(exc, Http404):
        return build_error_response(
            code='not_found',
            message='The requested resource was not found.',
            http_status=status.HTTP_404_NOT_FOUND,
        )

    if isinstance(exc, Throttled):
        wait_seconds = int(exc.wait) if exc.wait is not None else None
        message = (
            f'Too many requests. Please try again in {wait_seconds} seconds.'
            if wait_seconds
            else 'Too many requests. Please try again later.'
        )
        return build_error_response(
            code='rate_limited',
            message=message,
            http_status=status.HTTP_429_TOO_MANY_REQUESTS,
        )

    if isinstance(exc, APIException):
        detail = response.data.get('detail') if isinstance(response.data, dict) else str(exc)
        return build_error_response(
            code=str(getattr(exc, 'default_code', 'api_error')),
            message=str(detail),
            http_status=response.status_code,
        )

    return response
