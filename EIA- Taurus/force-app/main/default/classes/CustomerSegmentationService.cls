/**
* @description       : CCA-999 new Account segmentation process, fetches Customer_Segmentation__c and Segmentation Setting mdt records
* @author            :  Usman shaik
* @group             :
* @last modified on  : 07-05-2025
* @last modified by  : Usman shaik
**/
public with sharing class CustomerSegmentationService {
    private static List<Segmentation_Setting__mdt> SEGMENTATION_SETTINGS {
        get {
            if (SEGMENTATION_SETTINGS == null) {
                SEGMENTATION_SETTINGS = [
                    SELECT DeveloperName, Points__c, MaxValue__c,MinValue__c,Opportunity_Field__c, Field_Value__c, Comparison_Operator__c
                    FROM Segmentation_Setting__mdt
                    WHERE Active__c = TRUE and isDynamicSegmentaion__c=true
                ];
            }
            return SEGMENTATION_SETTINGS; 
        }
        private set;
    }
    
    private static List<Segmentation_Setting__mdt> SEGMENTATION_SETTINGS_MOCK {
        get {
            if (SEGMENTATION_SETTINGS_MOCK == null) {
                SEGMENTATION_SETTINGS_MOCK = new List<Segmentation_Setting__mdt>();
            }
            return SEGMENTATION_SETTINGS_MOCK;
        }
        private set;
    }
    
    public static Map<String, Map<String, Segmentation_Setting__mdt>> SEGMENTATION_SETTINGS_PER_FIELD {
        get {
            if (SEGMENTATION_SETTINGS_PER_FIELD == null) {
                SEGMENTATION_SETTINGS_PER_FIELD = new Map<String, Map<String, Segmentation_Setting__mdt>>();
                for (
                    Segmentation_Setting__mdt segmentSetting : (!SEGMENTATION_SETTINGS_MOCK.isEmpty() &&
                                                                Test.isRunningTest()
                                                                ? SEGMENTATION_SETTINGS_MOCK
                                                                : SEGMENTATION_SETTINGS)
                ) {
                    if (!SEGMENTATION_SETTINGS_PER_FIELD.containsKey(segmentSetting.Opportunity_Field__c)) {
                        SEGMENTATION_SETTINGS_PER_FIELD.put(
                            segmentSetting.Opportunity_Field__c,
                            new Map<String, Segmentation_Setting__mdt>()
                        );
                    }
                    SEGMENTATION_SETTINGS_PER_FIELD.get(segmentSetting.Opportunity_Field__c)
                        .put(segmentSetting.Field_Value__c, segmentSetting);
                }
            }
            return SEGMENTATION_SETTINGS_PER_FIELD;
        }
        private set;
    }
    
    public static Map<String, Set<String>> SEGMENTATION_SETTNGS_CS_FIELDS {
        get {
            if (SEGMENTATION_SETTNGS_CS_FIELDS == null) {
                SEGMENTATION_SETTNGS_CS_FIELDS = new Map<String, Set<String>>();
                Set<String> csFields = new Set<String>();
                for (String field : SEGMENTATION_SETTINGS_PER_FIELD.keySet()) {
                    if (field.contains('.')) {
                        List<String> fieldParts = field.split('\\.');
                        if (fieldParts[0] == Consts.SOBJECTS.API_NAME.CUSTOMER_SEGMENTATION) {
                            csFields.add(fieldParts[1]);
                        }  
                    }  
                }
                SEGMENTATION_SETTNGS_CS_FIELDS.put(Consts.SOBJECTS.API_NAME.CUSTOMER_SEGMENTATION, csFields);
            }
            return SEGMENTATION_SETTNGS_CS_FIELDS;
        }
        private set;
    }
    
    @TestVisible
    private static void mockSegmentationSettings(Segmentation_Setting__mdt segmentSetting) {
        SEGMENTATION_SETTINGS_MOCK.add(segmentSetting);
    }
    
    //Moved from batch class
    public static Decimal calculateSegment(Customer_Segmentation__c cs) {
        Decimal segmentationScore = 0;
        segmentationScore += addCSPoints(cs);
        return segmentationScore;
    }
    public static Decimal addCSPoints(Customer_Segmentation__c cs) {
        Decimal csPoints = 0;
        for (
            String csField : CustomerSegmentationService.SEGMENTATION_SETTNGS_CS_FIELDS.get(
                Consts.SOBJECTS.API_NAME.CUSTOMER_SEGMENTATION
            )
        ) {  
            String currentValue = String.valueOf(cs.get(csField));  
            Map<String, Segmentation_Setting__mdt> settingMapping = CustomerSegmentationService.SEGMENTATION_SETTINGS_PER_FIELD.get(
                Consts.SOBJECTS.API_NAME.CUSTOMER_SEGMENTATION +
                '.' +
                csField
            );
            csPoints += addPoints(currentValue, settingMapping);
        }
        return csPoints;
    }
    public static Decimal addPoints(String currentValue, Map<String, Segmentation_Setting__mdt> settingMapping) {
        for (String val : settingMapping.keySet()) {
            Segmentation_Setting__mdt setting = settingMapping.get(val);
            Decimal minValue = setting.MinValue__c;
            Decimal maxValue = setting.MaxValue__c;// we can pass min max if logic change
            COMPARISON_OPERATOR operator = String.isBlank(setting.Comparison_Operator__c)
                ? COMPARISON_OPERATOR.EQUALS_IGNORE_CASE
                : COMPARISON_OPERATOR.valueOf(setting.Comparison_Operator__c);
            if (compareValues(val, currentValue, operator, minValue ,maxValue )) {
                return setting.Points__c;
            }
        }
        return 0;
    }
    public static Boolean compareValues(String val, String currentValue, COMPARISON_OPERATOR comparisonOperator, Decimal minValue ,Decimal maxValue) {
        if (String.isBlank(currentValue)) {
            return String.isBlank(val);
        }
        if (COMPARISON_OPERATOR.EQUALS_IGNORE_CASE == comparisonOperator) {
            return currentValue.equalsIgnoreCase(val);
        } else if (COMPARISON_OPERATOR.IN_BETWEEN == comparisonOperator) {
            system.debug('minValue>maxValue>>>'+minValue +'>>>'+maxValue);
            if(minValue !=null && maxValue !=null){
                if(Decimal.valueOf(currentValue) >=minValue && Decimal.valueOf(currentValue) <=maxValue ){
                    return true;
                }else {
                    return false;
                }
                
            }
            
        }
        
        return false;
    }
    public enum COMPARISON_OPERATOR {
        EQUALS_IGNORE_CASE,
            IN_BETWEEN
            }
}