from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response

from ...models import (
    ChurchInfo,
    ChurchInfoTranslation,
    CoreBelief,
    CoreBeliefTranslation,
)
from ..exceptions import build_error_response
from ..querysets import build_translation_prefetch
from ..serializers import ChurchInfoSerializer, CoreBeliefSerializer
from .base import ChurchBaseAPIView


class ChurchInfoAPIView(ChurchBaseAPIView):
    http_method_names = ('get', 'head', 'options')

    def get(self, request: Request, /) -> Response:
        language = self.get_request_language()
        ctx = self.get_serializer_context(request, language)

        church_info = (
            ChurchInfo.objects
            .prefetch_related(
                build_translation_prefetch(
                    ChurchInfoTranslation,
                    language,
                    only_fields=(
                        'id',
                        'church_info_id',
                        'language',
                        'tagline',
                        'subtitle',
                        'about_summary',
                        'mission_statement',
                        'pastors_bio',
                        'directions_note',
                        'esl_course_info',
                        'giving_info',
                    ),
                )
            )
            .first()
        )

        if church_info is None:
            return build_error_response(
                code='not_found',
                message='Church information has not been configured yet.',
                http_status=status.HTTP_404_NOT_FOUND,
            )

        core_beliefs = list(
            CoreBelief.objects
            .filter(is_published=True)
            .only('id', 'uuid', 'order', 'scripture_references')
            .prefetch_related(
                build_translation_prefetch(
                    CoreBeliefTranslation,
                    language,
                    only_fields=('id', 'belief_id', 'language', 'title', 'summary'),
                )
            )
            .order_by('order', 'id')
        )

        return Response(
            {
                'language': language,
                'info': ChurchInfoSerializer(church_info, context=ctx).data,
                'core_beliefs': CoreBeliefSerializer(core_beliefs, many=True, context=ctx).data,
            },
            status=status.HTTP_200_OK,
        )
