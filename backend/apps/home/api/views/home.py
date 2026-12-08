from rest_framework.views import APIView
from rest_framework.request import Request
from rest_framework.response import Response
from rest_framework import status


class HomeAPIView(APIView):

    # baraye get post put patch delete , dar web va mobile agar head va options ra hazf konim , be moshkel mikhorim?

    def get(self, request: Request, /):

        print(type(request))

        data = {
            'message': 'I am Home API View',
            'method': request.method,
            'content_type': request.content_type
        }

        return Response(
            data,
            status.HTTP_200_OK,
        )

    def post(self, request: Request, /):

        data = {
            'message': 'I am Home API View',
            'method': request.method,
            'content_type': request.content_type
        }

        print(request.GET)
        print(request.POST)
        print(request.data)
        print(request.query_params)
        print(request.user) # tavasote autehtnication por mishe ?
        print(request.auth) # tavasote autehtnication por mishe ?
        print(request.META)
        print(request.session)
        print(request.stream)
        print(type(request.query_params.get('name')))

        return Response(
            data,
            status.HTTP_200_OK,
        )