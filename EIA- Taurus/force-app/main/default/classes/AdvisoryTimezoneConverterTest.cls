@isTest
private class AdvisoryTimezoneConverterTest {

    @isTest
    static void testConvertToGMTMinus8() {
        
        Test.startTest();
        //Call the private method to set a default Datetime value
        AdvisoryTimezoneConverter.inputDatetime = Datetime.newInstanceGmt(2023, 12, 04, 06, 00, 0);
        // Call the method to convert to GMT -8:00
        Datetime convertedDatetime = AdvisoryTimezoneConverter.convertToGMTMinus8();
        System.debug('Convertted Time: '+convertedDatetime);
        Test.stopTest();

        // Perform assertions to verify the conversion
        // For example, you might want to check the day, month, year, etc.
        System.assertEquals(03, convertedDatetime.dayGMT(), 'Day should be adjusted for GMT -8:00');
        System.assertEquals(12, convertedDatetime.monthGMT(), 'Month should be the same');
        System.assertEquals(2023, convertedDatetime.yearGMT(), 'Year should be the same');
        System.assertEquals(22, convertedDatetime.hourGMT(), 'Hour should be adjusted for GMT -8:00');
        System.assertEquals(0, convertedDatetime.minuteGMT(), 'Minute should be the same');
        System.assertEquals(0, convertedDatetime.secondGMT(), 'Second should be the same');
        
    }
}