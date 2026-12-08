from rest_framework.views import APIView
lazy from rest_framework.response import Response # fahjat dar avalin bar tasir dare?
lazy from rest_framework import status # fahjat dar avalin bar tasir dare?
lazy from rest_framework.request import Request

from rest_framework.permissions import IsAuthenticated, AllowAny


class HomeAPIView(APIView):

    # chera ba in ?format=api hanooz kar mikone?

    #permission_classes = (IsAuthenticated,) # agar chanta bashe , tartibeshc chejurie?
	# in global ra overide mikone ya ezafe mikone behesh?
	#WWW-Authenticate che khahad bood ba JWT agar 401 bede
	#request.auth che khahad bud ?

	# http_method_names = ('get', 'post', 'head', 'options')

	# options

    permission_classes = (AllowAny,)

    def get(self, request: Request, /): # format baraye argument ha chist?

        # Vary Accept chist?
        # content type?

        


		

        data = {'message': ' سلام'}
        #print(request.query_params)
        #print(request.data)
        #print(request.GET)
        #print(request.POST)
        print(request.user)
        print(request.auth)
        #print(request.method)
        #print(request.content_type)
        
		

		 
        response = Response(
            data=data,
            status=status.HTTP_200_OK
        )
        return response
		
	# def post(self, request: Request, /):

	# 	print(request.POST)
	# 	print(request.data)

	# 	data = {'message': ' I am OKay'}
	# 	return Response(
	# 		data=data,
	# 		status=status.HTTP_200_OK
	# 	)









# from permissions import IsOwnerOrReadOnly

# INA head mikhan ya options?






