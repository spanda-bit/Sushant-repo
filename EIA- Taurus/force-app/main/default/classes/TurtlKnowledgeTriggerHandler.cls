public with sharing class TurtlKnowledgeTriggerHandler {
    //mapping of the table and it's respective array field.
    private static Map<String, String> fieldMap = new Map<String, String>{
        'trt_p_sup_ben_one_cov_table__c' => 'trt_p_sup_ben_one_cov_table_array__c',
        'trt_sup_ben_one_pricing_table__c' => 'trt_sup_ben_one_pricing_table_array__c',
        'trt_additional_cov_info_table_one__c' => 'trt_additional_cov_info_table_one_array__c',
        'trt_additional_cov_info_table_thre__c' => 'trt_additional_cov_info_tab_three_array__c',
        'trt_additional_cov_info_table_two__c' => 'trt_additional_cov_info_table_two_array__c',
        'trt_man_ben_one_pricing_table_bg__c' => 'trt_man_ben_one_pricing_table_bg_array__c',
        'trt_man_ben_two_pricing_table_bg__c' => 'trt_man_ben_two_pricing_table_bg_array__c',
        'trt_man_ben_three_pricing_table_bg__c' => 'trt_man_ben_three_pricing_table_bg_array__c',
        'trt_man_ben_four_pricing_table_bg__c' => 'trt_man_ben_four_pricing_table_bg_array__c',
        'trt_man_ben_five_pricing_table_bg__c' => 'trt_man_ben_five_pricing_table_bg_array__c',
        'trt_man_ben_six_pricing_table_bg__c' => 'trt_man_ben_six_pricing_table_bg_array__c',
        'trt_sup_ben_one_pricing_table_bg__c' => 'trt_sup_ben_one_pricing_table_bg_array__c',
        'trt_sup_ben_two_pricing_table_bg__c' => 'trt_sup_ben_two_pricing_table_bg_array__c',
        'trt_sup_ben_three_pricing_table_bg__c' => 'trt_sup_ben_three_pricing_table_bg_array__c',
        'trt_sup_ben_four_pricing_table_bg__c' => 'trt_sup_ben_four_pricing_table_bg_array__c',
        'trt_sup_ben_five_pricing_table_bg__c' => 'trt_sup_ben_five_pricing_table_bg_array__c',
        'trt_sup_ben_six_pricing_table_bg__c' => 'trt_sup_ben_six_pricing_table_bg_array__c'
    };
    //Map of number of additional table to it's respective array values.
    private static Map<String, String> tableNumberToArray = new Map<String, String>{
        '1' => 'one',
        '2' => 'one, two',
        '3' => 'one, two, three'
    };

    /**
     * clenHtmlTags will used to remove the unnecessary tags or remove unnecessary CSS between the tags 
     */
    public static String cleanHtmlTags(String htmlTable){
        Map<String, String> tagsToReplace = new Map<String, String>{
            '<div[^>]*>' => '',
            '<\\/div>' => '',
            '<span[^>]*>' => '',
            '<\\/span>' => '',
            '<font[^>]*>' => '',
            '<\\/font>' => '',
            '<td[^>]*>' => '<td>',
            '<table[^>]*>' => '<table>'
        };
        
        for (String tag : tagsToReplace.keySet()) {
            htmlTable = htmlTable.replaceAll(tag, tagsToReplace.get(tag));
        }

        return htmlTable;
    }
    /**
     * getTheTableContent will be calling the TurtlTableRowExtractor methods to get the Json data from table.
     */
    public static String getTheTableContent(String cleanedTable){
        TurtlTableRowExtractor extractor = new TurtlTableRowExtractor();
        return extractor.convertToJson(extractor.extractTableContent(cleanedTable));
    }

    /**
     * modifyFieldsBeforeInsertion will check use the fieldMap and tableNumberToArray maps.
     * fieldMap contains the key as the table field and value as the respective array field.
     * In this function we use sObject.get(fieldName) function which brings the value of the field based on the fieldAPIName passed as String.
     * We also use sObject.put(fieldName, value) this function will update the value of the specified field to the value provided in the value parameter.
     * Additional table array is fetched by the value that is of trt_additional_cov_tables__c as they key is same as the value of it.
     * 
     * @param record The inserted Knowledge__kav record.
     * @return The modified Knowledge__kav record.
     */
    public static Knowledge__kav modifyFieldsBeforeInsertion(Knowledge__kav record){

        String cleanedValue;

        for (String field : fieldMap.keySet()) {
            if (record.get(field) != null) {
                cleanedValue = cleanHtmlTags((String)record.get(field));//Remember that sObject.get(fieldName) returns value as Object. Thus, we need to convert it into String.
                record.put(field, cleanedValue);
                record.put(fieldMap.get(field), getTheTableContent(cleanedValue));
            }
        }
        // Check the value of trt_additional_cov_tables__c and update trt_additional_cov_tables_array__c
        if (record.trt_additional_cov_tables__c != null) {
            record.trt_additional_cov_tables_array__c = tableNumberToArray.get(record.trt_additional_cov_tables__c);
        }
    
        return record;
    }
    /**
     * This function modifies fields before an update operation on a Knowledge__kav record.
     * It cleans HTML tags, extracts table content, and updates related array fields.
     * Additionally, it processes the trt_additional_cov_tables__c field to generate an array.
     *
     * @param record The updated Knowledge__kav record.
     * @param oldRecord The original Knowledge__kav record before the update.
     * @return The modified Knowledge__kav record.
     */
    public static Knowledge__kav modifyFieldsBeforeUpdate(Knowledge__kav record, Knowledge__kav oldRecord){

        String cleanedValue;
        for (String field : fieldMap.keySet()) {
            if (record.get(field) != oldRecord.get(field)) {
                if (record.get(field) != null) {
                    cleanedValue = cleanHtmlTags((String)record.get(field));//Remember that sObject.get(fieldName) returns value as Object. Thus, we need to convert it into String.
                    record.put(field, cleanedValue);
                    record.put(fieldMap.get(field), getTheTableContent(cleanedValue));
                } else {
                    record.put(fieldMap.get(field), null);
                }
            }
        }

        if(record.trt_additional_cov_tables__c != oldRecord.trt_additional_cov_tables__c){
            if(record.trt_additional_cov_tables__c != null){
                record.trt_additional_cov_tables_array__c = tableNumberToArray.get(record.trt_additional_cov_tables__c);
            }
            else
            record.trt_additional_cov_tables_array__c = null;
        }

        return record;
    }
}