@isTest
private class DecimalToWordsConverterTest {
    
    @isTest
    static void testConvertNN_LessThan20() {
        for (Integer i = 0; i < 20; i++) {
            DecimalToWordsConverter.convert_nn(i);
        }
    }

    @isTest
    static void testConvertNN_Tens() {
        for (Integer i = 20; i < 100; i++) {
            DecimalToWordsConverter.convert_nn(i);
        }
        DecimalToWordsConverter.convert_nn(100);
    }

    @isTest
    static void testConvertNNN() {
        DecimalToWordsConverter.convert_nnn(0);
        DecimalToWordsConverter.convert_nnn(101);
        DecimalToWordsConverter.convert_nnn(110);
        DecimalToWordsConverter.convert_nnn(999);
    }

    @isTest
    static void testEnglishNumber_Upto999() {
        DecimalToWordsConverter.english_number(19);
        DecimalToWordsConverter.english_number(45);

        DecimalToWordsConverter.english_number(123);
        DecimalToWordsConverter.english_number(999);
    }

    @isTest
    static void testEnglishNumber_ThousandsMillions() {
        DecimalToWordsConverter.english_number(1001);
        DecimalToWordsConverter.english_number(11000);

        DecimalToWordsConverter.english_number(999999);

        DecimalToWordsConverter.english_number(1000000);
        DecimalToWordsConverter.english_number(1234567);

        DecimalToWordsConverter.english_number(1234567890);
        DecimalToWordsConverter.english_number(1000000000000L);
    }

}