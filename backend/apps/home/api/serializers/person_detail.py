from rest_framework import serializers


class PersonDetailSerializer(serializers.Serializer): # dgar argument haye mavarede zir?

    id = serializers.BigIntegerField()
    uuid = serializers.UUIDField()
    name = serializers.CharField()
    age = serializers.IntegerField()
    email = serializers.EmailField()
