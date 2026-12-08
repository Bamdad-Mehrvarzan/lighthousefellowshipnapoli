from dataclasses import dataclass
import math
from typing import Generic, TypeVar

from django.db.models import QuerySet
from rest_framework.exceptions import ValidationError
from rest_framework.request import Request

TModel = TypeVar('TModel')


@dataclass(frozen=True, slots=True)
class PaginatedResult(Generic[TModel]):
    items: list[TModel]
    count: int
    page: int
    page_size: int
    total_pages: int
    has_next: bool
    has_previous: bool

    def build_response_dict(self, serialized_items: list[dict[str, object]]) -> dict[str, object]:
        return {
            'count': self.count,
            'page': self.page,
            'page_size': self.page_size,
            'total_pages': self.total_pages,
            'has_next': self.has_next,
            'has_previous': self.has_previous,
            'results': serialized_items,
        }


def _parse_positive_int(raw: str | None, *, default: int, field_name: str, max_value: int) -> int:
    if raw is None or raw == '':
        return default
    try:
        value = int(raw)
    except ValueError as exc:
        raise ValidationError({field_name: 'Must be a valid integer.'}) from exc
    if value < 1:
        raise ValidationError({field_name: 'Must be greater than or equal to 1.'})
    return min(value, max_value)


def paginate_queryset(
    request: Request,
    queryset: QuerySet[TModel],
    *,
    default_page_size: int = 20,
    max_page_size: int = 50,
) -> PaginatedResult[TModel]:
    page = _parse_positive_int(
        request.query_params.get('page'),
        default=1,
        field_name='page',
        max_value=10_000,
    )
    page_size = _parse_positive_int(
        request.query_params.get('page_size'),
        default=default_page_size,
        field_name='page_size',
        max_value=max_page_size,
    )

    total_count = queryset.count()
    total_pages = math.ceil(total_count / page_size) if total_count > 0 else 0

    offset = (page - 1) * page_size
    items = list(queryset[offset : offset + page_size])

    return PaginatedResult(
        items=items,
        count=total_count,
        page=page,
        page_size=page_size,
        total_pages=total_pages,
        has_next=page < total_pages,
        has_previous=page > 1 and total_pages > 0,
    )
