# mode: run

cdef struct ArrayFields:
    int narrow[2][3]
    int wide[4][5]


def array_field_memoryviews():
    """
    >>> array_field_memoryviews()
    ((2, 3), (4, 5), (27, -43))
    """
    cdef ArrayFields fields
    fields.narrow[1][2] = 27
    fields.wide[3][4] = -43
    cdef int[:, :] narrow = fields.narrow
    cdef int[:, :] wide = fields.wide
    return ((narrow.shape[0], narrow.shape[1]),
            (wide.shape[0], wide.shape[1]),
            (narrow[1, 2], wide[3, 4]))


cdef struct NestedArrayFields:
    int narrow[2][3][2]
    int wide[4][3][5]


def array_field_memoryviews_with_nested_widths():
    """
    >>> array_field_memoryviews_with_nested_widths()
    ((2, 3, 2), (4, 3, 5), (15, -22))
    """
    cdef NestedArrayFields fields
    fields.narrow[1][2][1] = 15
    fields.wide[3][2][4] = -22
    cdef int[:, :, :] narrow = fields.narrow
    cdef int[:, :, :] wide = fields.wide
    return ((narrow.shape[0], narrow.shape[1], narrow.shape[2]),
            (wide.shape[0], wide.shape[1], wide.shape[2]),
            (narrow[1, 2, 1], wide[3, 2, 4]))
