from itertools import chain

import Cython.Compiler.PyrexTypes as PT
from ...TestUtils import TimedTest


class TestMethodDispatcherTransform(TimedTest):

    def test_widest_numeric_type(self):
        def assert_widest(type1, type2, widest):
            self.assertEqual(widest, PT.widest_numeric_type(type1, type2))

        assert_widest(PT.c_int_type, PT.c_long_type, PT.c_long_type)
        assert_widest(PT.c_double_type, PT.c_long_type, PT.c_double_type)
        assert_widest(PT.c_longdouble_type, PT.c_long_type, PT.c_longdouble_type)

        cenum = PT.CEnumType("E", "cenum", typedef_flag=False)
        assert_widest(PT.c_int_type, cenum, PT.c_int_type)


class TestSpanningTypes(TimedTest):

    def test_reduce_spanning_types(self):
        def assert_spanning(types, spanning):
            self.assertEqual(spanning, PT.reduce_spanning_types(types))

        pyint = PT.BuiltinObjectType('int', 'c_int')
        pyfloat = PT.BuiltinObjectType('float', 'c_float')
        pybool = PT.BuiltinObjectType('bool', 'c_bool')

        # C integer and floating point types can be widened without changing their Python value type.
        assert_spanning([PT.c_int_type, PT.c_long_type], PT.c_long_type)
        assert_spanning([PT.c_float_type, PT.c_double_type], PT.c_double_type)
        assert_spanning([pyfloat, PT.c_double_type], PT.c_double_type)
        # Changing the Python value type is not acceptable.
        assert_spanning([pyint, pyfloat], PT.py_object_type)
        assert_spanning([pybool, pyint], PT.py_object_type)
        assert_spanning([PT.c_double_type, PT.c_double_complex_type], PT.py_object_type)


class TestBuiltinTypes(TimedTest):

    BUILTIN_FLAGS_MAPPING = {
        'is_pyint_type': ['int'],
        'is_pyfloat_type': ['float'],
        'is_pybool_type': ['bool'],
        'is_pycomplex_type': ['complex'],
        'is_pylist_type': ['list'],
        'is_pytuple_type': ['tuple'],
        'is_pydict_type': ['dict'],
        'is_pyfrozendict_type': ['frozendict'],
        'is_pyanydict_type': ['dict', 'frozendict'],
        'is_pyset_type': ['set'],
        'is_pyfrozenset_type': ['frozenset'],
        'is_pyanyset_type': ['set', 'frozenset'],
        'is_pybytes_type': ['bytes'],
        'is_pystr_type': ['str'],
        'is_pybytearray_type': ['bytearray'],
        'is_pymemoryview_type': ['memoryview'],
        'is_builtin_sequence': ['list', 'tuple', 'bytes', 'str', 'bytearray'],
        'is_bytes_or_str_or_bytearray': ['bytes', 'str', 'bytearray'],
        'has_uniform_element_type': ['list', 'set', 'frozenset'],
        'supports_container_type': [
            'list', 'dict', 'frozendict', 'set', 'frozenset', 'dict_keys', 'dict_values', 'dict_items',
            'zip', 'reversed'
        ],
        'is_exception_type': PT.KNOWN_EXCEPTION_NAMES,
    }

    def test_set_builtin_type_flags(self):
        builtin_flags = set(chain.from_iterable(PT.BuiltinObjectType._builtin_type_flag_mapping.values()))
        builtin_types = set(chain.from_iterable(self.BUILTIN_FLAGS_MAPPING.values()))

        self.assertSetEqual(builtin_flags, set(self.BUILTIN_FLAGS_MAPPING))
        self.assertSetEqual(set(PT.BuiltinObjectType._builtin_type_flag_mapping), builtin_types)

        for attr in builtin_flags:
            self.assertIs(getattr(PT.PyrexType, attr), False)
            for type_name in self.BUILTIN_FLAGS_MAPPING[attr]:
                self.assertIs(
                    getattr(PT.BuiltinObjectType(type_name, f'c_{type_name}'), attr),
                    True,
                    f"{attr} should be set for {type_name}"
                )


class TestTypeIdentifiers(TimedTest):

    TEST_DATA = [
        ("char*", "char__ptr"),
        ("char *", "char__ptr"),
        ("char **", "char__ptr__ptr"),
        ("_typedef", "_typedef"),
        ("__typedef", "__dundertypedef"),
        ("___typedef", "__dunder_typedef"),
        ("____typedef", "__dunder__dundertypedef"),
        ("_____typedef", "__dunder__dunder_typedef"),
        ("const __typedef", "__const___dundertypedef"),
        ("int[42]", "int__lArr42__rArr"),
        ("int[:]", "int__lArr__D__rArr"),
        ("int[:,:]", "int__lArr__D__comma___D__rArr"),
        ("int[:,:,:]", "int__lArr__D__comma___D__comma___D__rArr"),
        ("int[:,:,...]", "int__lArr__D__comma___D__comma___EL__rArr"),
        ("std::vector", "std__in_vector"),
        ("std::vector&&", "std__in_vector__fwref"),
        ("const std::vector", "__const_std__in_vector"),
        ("const std::vector&", "__const_std__in_vector__ref"),
        ("const_std", "const_std"),
    ]

    def test_escape_special_type_characters(self):
        test_func = PT._escape_special_type_characters  # keep test usage visible for IDEs
        function_name = "_escape_special_type_characters"
        self._test_escape(function_name)

    def test_type_identifier_for_declaration(self):
        test_func = PT.type_identifier_from_declaration  # keep test usage visible for IDEs
        function_name = test_func.__name__
        self._test_escape(function_name)

        # differences due to whitespace removal
        test_data = [
            ("const &std::vector", "const__refstd__in_vector"),
            ("const &std::vector<int>", "const__refstd__in_vector__lAngint__rAng"),
            ("const &&std::vector", "const__fwrefstd__in_vector"),
            ("const &&&std::vector", "const__fwref__refstd__in_vector"),
            ("const &&std::vector", "const__fwrefstd__in_vector"),
            ("void (*func)(int x, float y)",
             "975d51__void__lParen__ptrfunc__rParen__lParenint__spac__etc"),
            ("float ** (*func)(int x, int[:] y)",
             "31883a__float__ptr__ptr__lParen__ptrfunc__rParen__lPar__etc"),
        ]
        self._test_escape(function_name, test_data)

    def _test_escape(self, func_name, test_data=TEST_DATA):
        escape = getattr(PT, func_name)
        for declaration, expected in test_data:
            escaped_value = escape(declaration)
            self.assertEqual(escaped_value, expected, "%s('%s') == '%s' != '%s'" % (
                func_name, declaration, escaped_value, expected))
            # test that the length has been successfully capped
            self.assertLessEqual(len(escaped_value), 64)


class TestTypeOrder(TimedTest):
    # Sorting types orders the specialisations of fused functions, which decides the specialisation
    # that a Python argument maps to.  The order must not depend on the memory addresses of the types.

    def test_unordered_types_keep_their_order(self):
        class TypeA(PT.BaseType):
            pass

        class TypeB(PT.BaseType):
            pass

        a, b = TypeA(), TypeB()
        self.assertEqual(sorted([a, b]), [a, b])
        self.assertEqual(sorted([b, a]), [b, a])

    def test_typedef_and_numeric_type(self):
        my_int = PT.CTypedefType("my_int", PT.c_int_type, "my_int")
        self.assertEqual(sorted([my_int, PT.c_long_type]), [PT.c_long_type, my_int])
        self.assertEqual(sorted([PT.c_long_type, my_int]), [PT.c_long_type, my_int])
