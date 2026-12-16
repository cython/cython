# mode: compile

cdef packed struct Item:
    int value
    char name[5]


cdef packed struct Record:
    long long index
    Item items[2]
    Item grid[2][3]


def read(const Record[:] records):
    return records[0].items[1].value, records[0].grid[1][2].value
