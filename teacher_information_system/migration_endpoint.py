import hmac
import logging
import os
from io import StringIO

from django.core.management import call_command
from django.db import connections
from django.http import HttpResponseNotAllowed, HttpResponseNotFound, JsonResponse
from django.views.decorators.csrf import csrf_exempt


logger = logging.getLogger(__name__)


@csrf_exempt
def repair_teacher_migrations(request):
    if request.method != 'POST':
        return HttpResponseNotAllowed(['POST'])

    expected_token = os.environ.get('MIGRATION_TOKEN', '')
    supplied_token = request.headers.get('X-Migration-Token', '')
    if not expected_token or not hmac.compare_digest(supplied_token, expected_token):
        return HttpResponseNotFound()

    output = StringIO()
    try:
        with connections['default'].cursor() as cursor:
            cursor.execute("DELETE FROM django_migrations WHERE app = %s", ['teachers'])
            removed_migration_records = cursor.rowcount
        call_command('migrate', database='default', interactive=False, verbosity=1, stdout=output)
    except Exception:
        logger.exception('Teacher database migration repair failed.')
        return JsonResponse({'status': 'migration failed'}, status=500)

    return JsonResponse({
        'status': 'teacher migrations applied',
        'removed_migration_records': removed_migration_records,
        'output': output.getvalue(),
    })
