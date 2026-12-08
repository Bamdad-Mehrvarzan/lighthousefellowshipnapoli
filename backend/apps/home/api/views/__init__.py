from .home import HomeAPIView
from .person_list import PersonListAPIView, PersonListMSAPIView, PersonListValAPIView
from .person_detail import PersonDetailAPIView
from .person_create import PersonCreateAPIView
from .question_list import QuestionListAPIView
from .question_update import QuestionUpdateAPIView
from .question_delete import QuestionDeleteAPIView

from .questions_generic import (
    QuestionGenericListAPIView,
)