from rest_framework import serializers
from rest_framework.validators import UniqueValidator
from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password

User = get_user_model()

class UserRegisterSerializer2(serializers.Serializer): # model serializer konim ya chi?
    email = serializers.EmailField(
        required=True,
        validators=[UniqueValidator(queryset=User.objects.all())]
    ) # daghighan az roo model negah shavad - behtar nist , ba key , username begirim? koochik bozorg va mavarede daroone class Meta model
    password = serializers.CharField(
        required=True, # validator dare?
        write_only=True,
        validators=[validate_password],
    ) # password validators
    password2 = serializers.CharField(
        required=True, # validator dare?
        write_only=True,
        validators=[validate_password],
    ) # password validators




    def validate_email(self, value): # key ejra mishe? # agar ersal nashode bud chi ?

        if value == 'boos@boos.com':
            raise serializers.ValidationError('BOOO BOOOS')
            
        return value  # hamina bayad return beshe?


    def validate(self, data): # in key ejra mishe?
        if data['password'] != data['password2']:
            raise serializers.ValidationError('Password must match')
        return data  # hamina bayad return beshe?


class UserRegisterSerializer3(serializers.ModelSerializer):

    class Meta:
        model = User
        fields = ('email', 'password')
        # extra_kwargs = {
        #     'password' : {'write_only': True}
        # }


class UserRegisterSerializer(serializers.Serializer):

    username = serializers.EmailField(
        required=True,
        trim_whitespace=True,
        max_length=User._meta.get_field('email').max_length,
    )
    password = serializers.CharField(
       required=True,
       trim_whitespace=False,
       validators = [validate_password],
       write_only=True,
    )
 # tasiri nadare age tuple bezarim?