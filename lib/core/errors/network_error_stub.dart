/// Web: the browser reports network failures as client exceptions, which the
/// Serverpod client already wraps.
bool isPlatformNetworkError(Object e) => false;
