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
  'Meta': 'Goals',
  'Calendario': 'Calendar',
  'Más': 'More',
  'Preferencias': 'Preferences',
  'Moneda': 'Currency',
  'Idioma': 'Language',
  'Cargando monedas…': 'Loading currencies…',
  'No se pudieron cargar las monedas.': 'Could not load currencies.',
  'No hay monedas disponibles.': 'No currencies available.',
  'No se pudo guardar la preferencia.': 'Could not save the preference.',
  'No se pudo completar la sincronización automática de Gmail.':
      'Automatic Gmail sync could not finish.',
  'Cuenta y sincronización': 'Account and sync',
  'Conectar Gmail': 'Connect Gmail',
  'Sincronización automática al abrir la app. Gestiona el permiso de Gmail aquí.':
      'Manage Gmail access for automatic sync when the app opens.',
  'Sesión de Google': 'Google session',
  'Cuenta conectada': 'Connected account',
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
  'Sin definir': 'Undefined',
  'Por definir': 'Pending',
  'Descartar cambios': 'Discard changes',
  'Se perderán los datos que aún no guardaste.':
      'Your unsaved changes will be lost.',
  'Editar gasto': 'Edit expense',
  'Nuevo gasto': 'New expense',
  'Abrir menú de creación': 'Open creation menu',
  'Cerrar menú de creación': 'Close creation menu',
  'Acciones de calendario': 'Calendar actions',
  'Completa el monto y selecciona la moneda correcta':
      'Enter the amount and select the correct currency',
  'Actualiza los datos del movimiento': 'Update the expense details',
  'Registra un movimiento manual': 'Record an expense manually',
  'Monto': 'Amount',
  'Fecha y hora': 'Date and time',
  'Origen': 'Source',
  'Destinatario': 'Payee',
  'Ej. Mercado Central': 'e.g. Central Market',
  'Categoría': 'Category',
  'Ej. Alimentación': 'e.g. Food',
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
  'Aquí aparecerán únicamente los días con gastos.':
      'Only days with expenses appear here.',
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
  'Eliminar gasto': 'Delete expense',
  'Se retirará de tus movimientos.': 'This expense will be removed.',
  'No pudimos cargar tus categorías': 'Could not load your categories',
  'Revisa tu conexión y vuelve a intentar.':
      'Check your connection and try again.',
  'Límites y reglas para clasificar gastos':
      'Set limits and rules to classify expenses',
  'Moneda de límites': 'Limit currency',
  'Hay cambios pendientes': 'Unsaved changes',
  'Guarda para aplicar el conjunto de categorías.':
      'Save to apply the category changes.',
  'Aún no tienes categorías': 'No categories yet',
  'Añade una categoría para organizar tus gastos.':
      'Add a category to organize your expenses.',
  '+ Categoría': '+ Category',
  'Procesando…': 'Processing…',
  'Guardar cambios': 'Save changes',
  'Aplicar reglas a gastos existentes': 'Apply rules to existing expenses',
  'Categorías guardadas.': 'Categories saved.',
  'Aplicar reglas': 'Apply rules',
  'Revisa el alcance antes de ejecutar.':
      'Review what the rules will apply to.',
  'Periodo': 'Period',
  'Últimos 365 días': 'Last 365 days',
  'Reemplazar categorías existentes': 'Replace existing categories',
  'Se recalcularán categorías previas':
      'Existing categories will be recalculated',
  'El cambio puede afectar gastos editados a mano.':
      'This may affect expenses edited manually.',
  'Recalcular categorías': 'Recalculate categories',
  'Aplicar a gastos': 'Apply to expenses',
  'Cancelar': 'Cancel',
  'Editar categoría': 'Edit category',
  'Nueva categoría': 'New category',
  'El cambio quedará pendiente de guardar.': 'Save to commit the change.',
  'Añade un límite y una regla opcional.': 'Add a limit and an optional rule.',
  'Nombre': 'Name',
  'Ej. Ocio': 'e.g. Leisure',
  'Límite': 'Limit',
  'Sin patrón': 'No pattern',
  'Patrón': 'Pattern',
  'Texto del destinatario': 'Payee text',
  'Aplicar cambio': 'Apply change',
  'Quitar del borrador': 'Remove from draft',
  'Igual a': 'Equals',
  'Empieza con': 'Starts with',
  'Contiene': 'Contains',
  'Termina con': 'Ends with',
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
  'Límite excedido · {name}': 'Limit exceeded · {name}',
  '{amount} por encima del límite': '{amount} over the limit',
  'Al guardar, los límites se interpretarán en {code}.':
      'After saving, limits will use {code}.',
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
