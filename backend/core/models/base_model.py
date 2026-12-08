from django.db import models
from django.db.models.functions import UUID4
from django.utils.translation import gettext_lazy as _


class BaseModel(models.Model):
    """Abstract base model providing a UUID and audit timestamps.

    Concrete subclasses automatically receive an auto-incrementing 64-bit
    integer primary key (`id`, via `DEFAULT_AUTO_FIELD`, defaulting to
    `BigAutoField` in Django 6.0+) unless they explicitly define a custom
    primary key. The `uuid` field serves as a secondary unique identifier
    for external API references and public lookups.

    Note:
        Inherited fields from this abstract base model can be overridden
        with another field or value, or removed by setting them to `None`
        on subclasses.

        For high-write-volume subclasses where exposing creation timestamps
        in APIs is acceptable, override `uuid` with `db_default=UUID7()` to
        reduce B-tree index fragmentation.

        Because `uuid` uses `db_default` without a Python-level `default`,
        accessing `instance.uuid` before saving returns a `DatabaseDefault`
        sentinel rather than a `UUID` instance; PostgreSQL generates and
        returns the actual value upon `save()`.

        `updated_at` relies on `auto_now=True`, so it is updated
        automatically only on `Model.save()` (and only if included when
        `update_fields` is passed), not on `QuerySet.update()` or
        `QuerySet.bulk_update()`.

    Attributes:
        uuid: Non-editable, unique UUIDv4 generated at the database level
            (`db_default=UUID4()`) for external API references and lookups.
        created_at: Non-editable timestamp automatically set on creation
            (`auto_now_add=True`).
        updated_at: Non-editable timestamp automatically updated on each
            `Model.save()` call (`auto_now=True`).
    """

    uuid = models.UUIDField(
        verbose_name='UUID',
        unique=True,
        db_default=UUID4(),
        editable=False,
    )
    created_at = models.DateTimeField(
        verbose_name=_('created'),
        auto_now_add=True,
    )
    updated_at = models.DateTimeField(
        verbose_name=_('last updated'),
        auto_now=True,
    )

    class Meta:
        abstract = True
