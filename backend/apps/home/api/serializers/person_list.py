from rest_framework import serializers

from ...models import Person

class PersonListSerializer(serializers.Serializer): # dgar argument haye mavarede zir?

    id = serializers.BigIntegerField()
    uuid = serializers.UUIDField()
    name = serializers.CharField()
    age = serializers.IntegerField()
    email = serializers.EmailField()
    image = serializers.ImageField()


class PersonListMSSerializer(serializers.ModelSerializer): # dgar argument haye mavarede zir?

    class Meta:

        model = Person
        fields = ('id', 'uuid', 'name', 'age', 'email', 'image')
