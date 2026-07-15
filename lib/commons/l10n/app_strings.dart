import 'package:flutter/widgets.dart';

extension LocalizedStrings on BuildContext {
  String tr(String spanish, [Map<String, Object> values = const {}]) {
    final template = Localizations.localeOf(this).languageCode == 'en'
        ? (_english[spanish] ?? spanish)
        : spanish;
    return template.replaceAllMapped(RegExp(r'[{]([a-z]+)[}]'), (match) {
      return values[match[1]]?.toString() ?? match[0]!;
    });
  }
}

const _english = <String, String>{
  'Presupuesto': 'Budget',
  'Calendario': 'Calendar',
  'Moneda': 'Currency',
  'Perfil': 'Profile',
  'Configuración': 'Settings',
  'Gastos en CSV': 'Expenses in CSV',
  'Datos CSV': 'CSV data',
  'Moneda principal': 'Main currency',
  'Exportar/Importar datos': 'Export/Import data',
  'Exportar': 'Export',
  'Importar': 'Import',
  'Mes actual': 'Current month',
  'Últimos 30 días': 'Last 30 days',
  'Últimos 90 días': 'Last 90 days',
  'Todo el historial': 'All dates',
  'Rango personalizado': 'Custom range',
  'Período': 'Period',
  'Elegir fechas': 'Choose dates',
  'Todas las categorías': 'All categories',
  'Todas las monedas': 'All currencies',
  'Los gastos del archivo se añadirán a tu cuenta. Conserva los encabezados del CSV exportado.':
      'The expenses in the file will be added to your account. Keep the headers from the exported CSV.',
  'Quitar archivo': 'Remove file',
  'Seleccionar archivo CSV': 'Select CSV file',
  'Cambiar archivo': 'Change file',
  'Guardar CSV': 'Save CSV',
  'Importar CSV': 'Import CSV',
  'Procesando CSV': 'Processing CSV',
  'Elige las fechas para exportar.': 'Choose the dates to export.',
  'CSV guardado.': 'CSV saved.',
  'No se pudo guardar el CSV.': 'Could not save the CSV.',
  'No se pudo abrir el archivo CSV.': 'Could not open the CSV file.',
  'Gastos importados.': 'Expenses imported.',
  'No se pudo importar el CSV.': 'Could not import the CSV.',
  'Revisa los encabezados y los datos del CSV.':
      'Check the CSV headers and data.',
  'Selecciona un archivo CSV.': 'Select a CSV file.',
  'El archivo CSV está vacío.': 'The CSV file is empty.',
  'Idioma': 'Language',
  'No se pudieron cargar las monedas.': 'Could not load currencies.',
  'No hay monedas disponibles.': 'No currencies available.',
  'No se pudo guardar la preferencia.': 'Could not save the preference.',
  'No se pudo completar la sincronización automática de Gmail.':
      'Automatic Gmail sync could not finish.',
  'Conectar Gmail': 'Connect Gmail',
  'Cerrar sesión': 'Sign out',
  'Google solicitará permiso para leer los correos compatibles. La app no sincroniza si el permiso no está disponible.':
      'Google will ask for permission to read supported emails. Sync requires this permission.',
  'Ahora no': 'Not now',
  'Continuar': 'Continue',
  'No se encontraron gastos nuevos.': 'No new expenses found.',
  'No se pudo sincronizar con Gmail.': 'Could not sync with Gmail.',
  'Podrás volver con tu cuenta de Google.':
      'You can sign back in with your Google account.',
  'Continuar con Google': 'Continue with Google',
  'La sincronización de Gmail se activa aparte.':
      'Gmail sync is enabled separately.',
  'Tus gastos,\nen orden.': 'Keep your expenses\nin order.',
  'Registra y organiza tus gastos\nen un solo lugar.':
      'Track and organize your expenses\nin one place.',
  'Origen del gasto': 'Expense source',
  'Efectivo': 'Cash',
  'Sin definir': 'Not set',
  'Selecciona una condición.': 'Select a condition.',
  'Por definir': 'Pending',
  'Descartar cambios': 'Discard changes',
  'Se perderán los datos que aún no guardaste.':
      'Your unsaved changes will be lost.',
  'Editar gasto': 'Edit expense',
  'Acciones de creación': 'Create actions',
  'Abrir menú de creación': 'Open create menu',
  'Cerrar menú de creación': 'Close create menu',
  'Abrir menú de acciones': 'Open actions menu',
  'Nuevo gasto': 'New expense',
  'Completa el monto y selecciona la moneda correcta':
      'Enter the amount and select the correct currency',
  'Monto': 'Amount',
  'Fecha': 'Date',
  'Hora': 'Time',
  'Destinatario': 'Payee',
  'Ej. Mercado Central': 'e.g. Central Market',
  'Categoría': 'Category',
  'Cargando categorías…': 'Loading categories…',
  'Selecciona una categoría.': 'Select a category.',
  'Comentario': 'Note',
  'Opcional': 'Optional',
  'Guardando…': 'Saving…',
  'Guardar': 'Save',
  'No se pudo guardar el gasto.': 'Could not save the expense.',
  'Ingresa un monto mayor a cero.': 'Enter an amount greater than zero.',
  'Campo requerido.': 'Required field.',
  'Gastos': 'Expenses',
  'No se pudieron cargar los gastos': 'Could not load expenses',
  'Reintentar': 'Retry',
  'Sin gastos este mes': 'No expenses this month',
  'Elige un mes': 'Choose a month',
  'Total no disponible': 'Total unavailable',
  'Detalle del gasto': 'Expense details',
  'Sin categoría': 'Uncategorized',
  'Moneda sin identificar': 'Unknown currency',
  'Edita el gasto para seleccionar la moneda correcta.':
      'Edit the expense to select the correct currency.',
  'Sin comentario': 'No note',
  'Completar gasto': 'Complete expense',
  'Eliminando…': 'Deleting…',
  'Eliminar categoría': 'Delete category',
  'La categoría ya no está disponible.':
      'This category is no longer available.',
  'Ya existe una categoría con ese nombre.':
      'A category with that name already exists.',
  'Eliminar gasto': 'Delete expense',
  'Eliminar': 'Delete',
  'No se pudo eliminar el gasto.': 'Could not delete the expense.',
  'No pudimos cargar tus categorías': 'Could not load your categories',
  'Revisa tu conexión y vuelve a intentar.':
      'Check your connection and try again.',
  'Moneda de límites': 'Limit currency',
  'Aún no tienes categorías': 'No categories yet',
  'Procesando…': 'Processing…',
  'Gasto': 'Expense',
  'Tipo de categoría': 'Category type',
  'Límite mensual': 'Monthly limit',
  'Presupuesto mensual': 'Monthly budget',
  'El gasto debe cumplir todas las condiciones configuradas.':
      'The expense must meet all configured conditions.',
  'Configurada': 'Configured',
  'Seleccionar hora': 'Select time',
  'contiene «{text}»': 'contains “{text}”',
  'el destinatario {terms}': 'the payee {terms}',
  'el destinatario cumple alguna de estas alternativas ({terms})':
      'the payee matches one of these alternatives ({terms})',
  'hay un destinatario y su texto no contiene ninguno de estos términos ({terms})':
      'there is a payee and its text contains none of these terms ({terms})',
  'el monto en {currency} es mayor que {value}':
      'the amount in {currency} is greater than {value}',
  'el monto en {currency} es menor que {value}':
      'the amount in {currency} is less than {value}',
  'el monto en {currency} es igual a {value}':
      'the amount in {currency} equals {value}',
  'el monto en {currency} está entre {value} y {upper}':
      'the amount in {currency} is between {value} and {upper}',
  'el gasto ocurre después de las {value} (hora de Lima)':
      'the expense occurs after {value} (Lima time)',
  'el gasto ocurre antes de las {value} (hora de Lima)':
      'the expense occurs before {value} (Lima time)',
  'el gasto ocurre entre las {value} y las {upper} del día siguiente (hora de Lima)':
      'the expense occurs between {value} and {upper} the next day (Lima time)',
  'el gasto ocurre entre las {value} y las {upper} (hora de Lima)':
      'the expense occurs between {value} and {upper} (Lima time)',
  'el día del gasto en Lima es {days}':
      'the day of the expense in Lima is {days}',
  'Agrega condiciones para asignar gastos automáticamente.':
      'Add conditions to assign expenses automatically.',
  'Esta categoría se asignará automáticamente cuando {conditions}.':
      'This category will be assigned automatically when {conditions}.',
  'o': 'or',
  'y': 'and',
  'Coincidencias': 'Matching conditions',
  'Las condiciones se cumplen en conjunto.': 'All condition groups must match.',
  'Una inclusión basta y cualquier exclusión descarta el gasto.':
      'One inclusion is enough and any exclusion rules out the expense.',
  'No contiene': 'Does not contain',
  'Agregar coincidencia': 'Add condition',
  'Eliminar coincidencia': 'Remove condition',
  'Comparar monto': 'Compare amount',
  'Desde': 'From',
  'Hasta': 'To',
  'El intervalo cruza medianoche.': 'The time range crosses midnight.',
  'Ingresa un monto sin decimales.': 'Enter a whole amount.',
  'Usa hasta {digits} decimales.': 'Use up to {digits} decimal places.',
  'Monto inferior': 'Lower amount',
  'Monto superior': 'Upper amount',
  'Mayor que': 'Greater than',
  'Menor que': 'Less than',
  'Entre': 'Between',
  'El monto superior debe ser mayor o igual al inferior.':
      'The upper amount must be at least the lower amount.',
  'Horario': 'Time of day',
  'Horario de Lima': 'Lima time',
  'Moneda para comparar: {code}': 'Currency for comparisons: {code}',
  'Días de la semana en Lima': 'Days of the week in Lima',
  'La moneda de las categorías cambió. Revisa los montos.':
      'The category currency changed. Check the amounts.',
  'Comparar hora': 'Compare time',
  'Después de': 'After',
  'Antes de': 'Before',
  'Hora inicial': 'Start time',
  'Hora final': 'End time',
  'Selecciona las horas del intervalo.': 'Select the times for the range.',
  'Las horas del intervalo deben ser distintas.':
      'The start and end times must differ.',
  'Si la hora final es anterior, el intervalo cruza medianoche.':
      'The interval crosses midnight if the end time is earlier.',
  'Días': 'Days',
  'Cualquier día': 'Any day',
  'Ya tienes una categoría con ese nombre.':
      'You already have a category with that name.',
  'No se pudo guardar la categoría.': 'Could not save the category.',
  'Categorías guardadas.': 'Categories saved.',
  'Aplicar categorías': 'Apply categories',
  'Se revisan los gastos de los últimos {days} días.':
      'Expenses from the last {days} days are reviewed.',
  'La primera sincronización busca correos de los últimos {days} días.':
      'The first sync looks for emails from the last {days} days.',
  'Aplicando…': 'Applying…',
  'Actualizar gastos existentes': 'Update existing expenses',
  'Aplica el nuevo nombre a todos los gastos de esta categoría.':
      'Apply the new name to all expenses in this category.',
  'Reemplazar categorías existentes': 'Replace existing categories',
  'Cancelar': 'Cancel',
  'Aplicar cambios': 'Apply changes',
  'Esta coincidencia ya existe.': 'This match already exists.',
  'Editar categoría': 'Edit category',
  'Nueva categoría': 'New category',
  'El cambio quedará pendiente de guardar.': 'Save to commit the change.',
  'Añade un límite y una regla opcional.': 'Add a limit and an optional rule.',
  'Nombre': 'Name',
  'Ej. Ocio': 'e.g. Leisure',
  'Límite': 'Limit',
  'Sin patrón': 'No pattern',
  'Patrón': 'Pattern',
  'Texto': 'Text',
  'Texto del destinatario': 'Payee text',
  'Aplicar cambio': 'Apply change',
  'Igual a': 'Equals',
  'Contiene': 'Contains',
  'Cargando…': 'Loading…',
  'Cargar más': 'Load more',
  '+ Nuevo gasto': '+ New expense',
  'Consulta y organiza tus movimientos': 'Review and organize your expenses',
  'Filtrar': 'Filter',
  'Sincronizar Gmail': 'Sync Gmail',
  'Limpiar': 'Clear',
  'Movimientos recientes': 'Recent expenses',
  'Algunos gastos no se pudieron mostrar':
      'Some expenses could not be displayed',
  'Cargando movimientos': 'Loading expenses',
  'No pudimos cargar tus gastos': 'Could not load your expenses',
  'No hay coincidencias': 'No matches',
  'Aún no tienes gastos': 'No expenses yet',
  'Prueba otros filtros para buscar movimientos.': 'Try different filters.',
  'Registra un gasto o sincroniza tu Gmail.': 'Add an expense or sync Gmail.',
  'Importa gastos detectados en correos compatibles.':
      'Import expenses from supported emails.',
  'Permiso de lectura de Gmail': 'Gmail read permission',
  'Google te pedirá autorización para continuar.':
      'Google will ask for authorization to continue.',
  'Continuar a Google': 'Continue to Google',
  'Filtrar gastos': 'Filter expenses',
  'Busca por destinatario y moneda': 'Search by payee and currency',
  'Todas': 'All',
  'Aplicar filtros': 'Apply filters',
  'Limpiar filtros': 'Clear filters',
  'Volver al calendario': 'Back to calendar',
  'Análisis': 'Analysis',
  'Filtrar fechas': 'Filter dates',
  'TOTAL DE GASTOS': 'TOTAL EXPENSES',
  'No se pudo cargar el análisis': 'Could not load the analysis',
  'Sin gastos en este periodo': 'No expenses in this period',
  'Prueba con otro rango de fechas.': 'Try a different date range.',
  'Filtrar gastos por fechas': 'Filter expenses by date',
  'La sesión expiró.': 'Your session expired.',
  'El recurso no existe.': 'The resource does not exist.',
  'No hemos podido completar la operación.':
      'Could not complete the operation.',
  'El servicio devolvió datos inválidos.': 'The service returned invalid data.',
  'Operación cancelada.': 'Operation canceled.',
  'Selecciona una moneda.': 'Select a currency.',
  'Paisaje de {month} en Lima': 'Landscape for {month} in Lima',
  'Se sincronizaron {count} gastos.': 'Synced expenses: {count}.',
  'Gastos actualizados: {count}': 'Expenses updated: {count}',
  'Al guardar, los límites y montos de coincidencias se interpretarán en {code}.':
      'After saving, limits and matching amounts will use {code}.',
  'Excedido por {amount}': 'Over by {amount}',
  'Disponible {amount}': 'Available {amount}',
  'Gastado {spent} de {limit}': 'Spent {spent} of {limit}',
  'Límite de {name}: {spent} gastados de {limit}':
      '{name} limit: {spent} spent of {limit}',
  'Registros con datos inválidos: {count}.':
      'Records with invalid data: {count}.',
  'Sincronizando…': 'Syncing…',
  'El servicio tardó demasiado en responder.':
      'The service took too long to respond.',
  'No se pudo conectar con el servicio.': 'Could not connect to the service.',
  'Revisa los datos ingresados.': 'Check the information you entered.',
  'No tienes permiso para realizar esta operación.':
      'You do not have permission to perform this action.',
  'Los datos cambiaron. Actualiza e intenta otra vez.':
      'The data changed. Refresh and try again.',
  'Demasiadas solicitudes. Intenta más tarde.':
      'Too many requests. Try again later.',
  'No se pudo completar la operación.': 'Could not complete the operation.',
  'No se completó el inicio de sesión con Google.':
      'Google sign-in did not finish.',
  'No se pudo autorizar la sincronización con Gmail.':
      'Could not authorize Gmail sync.',
  'No se pudo leer la sesión guardada.': 'Could not read your saved session.',
  'No se pudo actualizar la sesión guardada.':
      'Could not update your saved session.',
};
