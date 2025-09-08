public with sharing class AdvisoryTimezoneConverter {

    @TestVisible private static Datetime inputDatetime = null;

    public static Datetime convertToGMTMinus8() {
        // Set the target timezone to GMT -8:00
        String targetTimezone = 'GMT-8:00';

        System.debug('Before Input: '+inputDatetime);
        inputDatetime = (inputDatetime == null ? Datetime.now() : inputDatetime);
        System.debug('Input Datetime: '+inputDatetime);

        // Format the inputDatetime in the target timezone
        String formattedDatetime = inputDatetime.format('yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'', targetTimezone);
        
        // Parse the formatted string back into Datetime with the correct format
        Datetime convertedDatetime = Datetime.newInstanceGmt(
            Integer.valueOf(formattedDatetime.substring(0, 4)),
            Integer.valueOf(formattedDatetime.substring(5, 7)),
            Integer.valueOf(formattedDatetime.substring(8, 10)),
            Integer.valueOf(formattedDatetime.substring(11, 13)),
            Integer.valueOf(formattedDatetime.substring(14, 16)),
            Integer.valueOf(formattedDatetime.substring(17, 19))
        );

        return convertedDatetime;
    }
}