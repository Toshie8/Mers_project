from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ('teachers', '0003_teacher_department'),
    ]

    operations = [
        migrations.AddField(
            model_name='teacher',
            name='contact_number',
            field=models.CharField(blank=True, max_length=30),
        ),
    ]
