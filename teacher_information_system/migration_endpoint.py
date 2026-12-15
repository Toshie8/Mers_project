import hmac
import logging
import os
from io import StringIO

from django.core.management import call_command
from django.http import HttpResponseNotAllowed, HttpResponseNotFound, JsonResponse
from django.views.decorators.csrf import csrf_exempt


logger = logging.getLogger(__name__)


@csrf_exempt
def run_migrations(request):
    if request.method != 'POST':
        return HttpResponseNotAllowed(['POST'])

    expected_token = os.environ.get('MIGRATION_TOKEN', '')
    supplied_token = request.headers.get('X-Migration-Token', '')
    if not expected_token or not hmac.compare_digest(supplied_token, expected_token):
        return HttpResponseNotFound()

    output = StringIO()
    try:
        for database in ('default', 'teachers'):
            call_command(
                'migrate',
                database=database,
                interactive=False,
                verbosity=1,
                stdout=output,
            )
    except Exception:
        logger.exception('Production database migration failed.')
        return JsonResponse({'status': 'migration failed'}, status=500)

    return JsonResponse({'status': 'migrations applied', 'output': output.getvalue()})
