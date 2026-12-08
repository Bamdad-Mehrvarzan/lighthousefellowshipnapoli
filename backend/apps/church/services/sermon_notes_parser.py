from dataclasses import dataclass
import re
from typing import Literal, TypedDict

from django.utils.translation import gettext as _

_BLANK_PATTERN = re.compile(r'\[([^\[\]]+)\]')


class TextSegmentDict(TypedDict):
    type: Literal['text']
    value: str


class BlankSegmentDict(TypedDict):
    type: Literal['blank']
    blank_id: str
    answer: str
    hint_length: int


SegmentDict = TextSegmentDict | BlankSegmentDict


@dataclass(frozen=True, slots=True)
class ParsedNotePoint:
    order: int
    segments: tuple[SegmentDict, ...]

    def to_dict(self) -> dict[str, object]:
        return {
            'order': self.order,
            'segments': list(self.segments),
        }


def validate_points_markup(markup: str) -> list[str]:
    """
    اعتبارسنجی سینتکس براکت‌ها قبل از ذخیره در Django Admin.
    از براکت‌های باز/بسته‌نشده، تو در تو یا خالی جلوگیری می‌کند.
    """
    errors: list[str] = []
    lines = [line.strip() for line in markup.splitlines() if line.strip()]
    if not lines:
        errors.append(_('Please enter at least one sermon note point.'))
        return errors

    for line_num, line in enumerate(lines, start=1):
        depth = 0
        bracket_content_start: int | None = None

        for idx, ch in enumerate(line):
            if ch == '[':
                if depth > 0:
                    errors.append(
                        _('Line %(line)d contains nested "[" brackets.') % {'line': line_num}
                    )
                    break
                depth = 1
                bracket_content_start = idx + 1
            elif ch == ']':
                if depth == 0:
                    errors.append(
                        _('Line %(line)d contains an unmatched "]" bracket.') % {'line': line_num}
                    )
                    break
                assert bracket_content_start is not None
                inner = line[bracket_content_start:idx].strip()
                if not inner:
                    errors.append(
                        _('Line %(line)d contains an empty blank "[]".') % {'line': line_num}
                    )
                depth = 0
                bracket_content_start = None

        if depth != 0:
            errors.append(
                _('Line %(line)d has an unclosed "[" bracket.') % {'line': line_num}
            )

    return errors


def parse_sermon_note_points(markup: str) -> list[ParsedNotePoint]:
    """
    تبدیل متن چندخطی با سینتکس [word] به ساختار تایپ‌شده برای API موبایل.
    مثال ورودی:
        "Faith is [trusting] when we cannot see."
    خروجی سگمنت‌ها:
        [{"type": "text", "value": "Faith is "},
         {"type": "blank", "blank_id": "p1_b1", "answer": "trusting", "hint_length": 8},
         {"type": "text", "value": " when we cannot see."}]
    """
    points: list[ParsedNotePoint] = []
    lines = [line.strip() for line in markup.splitlines() if line.strip()]

    for point_order, line in enumerate(lines, start=1):
        segments: list[SegmentDict] = []
        cursor = 0
        blank_index = 0

        for match in _BLANK_PATTERN.finditer(line):
            start, end = match.span()
            if start > cursor:
                segments.append({
                    'type': 'text',
                    'value': line[cursor:start],
                })

            blank_index += 1
            answer = match.group(1).strip()
            segments.append({
                'type': 'blank',
                'blank_id': f'p{point_order}_b{blank_index}',
                'answer': answer,
                'hint_length': len(answer),
            })
            cursor = end

        if cursor < len(line):
            segments.append({
                'type': 'text',
                'value': line[cursor:],
            })

        points.append(
            ParsedNotePoint(
                order=point_order,
                segments=tuple(segments),
            )
        )

    return points
