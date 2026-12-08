from rest_framework import serializers

from ...models import Person


def check_name(value):
    print('wow1')

    if value == 'KK':
        raise serializers.ValidationError('Name can not be KK')

class PersonCreateSerializer(serializers.Serializer): # dgar argument haye mavarede zir?

    name = serializers.CharField(
        max_length=Person._meta.get_field('name').max_length,
        validators = [check_name],
    )
    age = serializers.IntegerField() # Min value and maxvalue !
    email = serializers.EmailField(
        max_length=Person._meta.get_field('email').max_length,
    )
    email2 = serializers.EmailField(
        max_length=Person._meta.get_field('email').max_length,
    )


    def validate_name(self, value):
        # che zamani ejra mishe?
        # hatman meghdaresh amade?
        print("wow2")
        if value == 'BAMI':
            raise serializers.ValidationError('Name can not be BAMI')

        return value

    # in method akhar sar az hame ejra mishe
    def validate(self, data):
        print("wow3")
        if data['email'] != data['email2']:
            raise serializers.ValidationError('Emails must be same')
        return data



class PersonCreateSerializer2(serializers.ModelSerializer): # dgar argument haye mavarede zir?

    email2 = serializers.EmailField( #write only , required
        max_length=Person._meta.get_field('email').max_length,
    )

    class Meta:
        model = Person
        fields = ('name', 'age', 'email', 'email2')
        extra_kwargs = {
            #'password': {'write_only': True},
            'name': {'validators': (check_name,)}
            } # har fieldi ke miad bayad inja bashe


    def validate_name(self, value):
        # che zamani ejra mishe?
        # hatman meghdaresh amade?
        print("wow2")
        if value == 'BAMI':
            raise serializers.ValidationError('Name can not be BAMI')

        return value

    # # in method akhar sar az hame ejra mishe
    # def validate(self, data):
    #     print("wow3")
    #     if data['email'] != data['email2']:
    #         raise serializers.ValidationError('Emails must be same')
    #     return data