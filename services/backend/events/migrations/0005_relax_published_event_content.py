from django.db import migrations, models
from django.db.models import Q


class Migration(migrations.Migration):
    dependencies = [("events", "0004_event_publish_permission")]

    operations = [
        migrations.RemoveConstraint(
            model_name="event",
            name="event_published_content_complete",
        ),
        migrations.AddConstraint(
            model_name="event",
            constraint=models.CheckConstraint(
                condition=Q(publication_status="draft")
                | (
                    ~Q(poster="")
                    & ~Q(poster_metadata={})
                    & Q(published_at__isnull=False)
                ),
                name="event_published_poster_ready",
            ),
        ),
    ]
