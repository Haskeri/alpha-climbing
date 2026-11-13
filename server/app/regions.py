def normalize_region(value):
    """An omitted region is represented by SQL NULL."""
    if value is None:
        return None
    if not isinstance(value, str) or len(value.strip()) > 80:
        raise ValueError("Регион должен быть строкой длиной до 80 символов")
    return value.strip() or None
