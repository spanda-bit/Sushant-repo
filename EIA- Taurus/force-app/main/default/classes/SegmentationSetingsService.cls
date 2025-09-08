/**
 * @description       : EIA-3874 new Account segmentation process, fetches and mocks Segmentation Setting mdt records
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 01-11-2024
 * @last modified by  : Maciej Konczal
 **/
public with sharing class SegmentationSetingsService {
    private static List<Segmentation_Setting__mdt> SEGMENTATION_SETTINGS {
        get {
            if (SEGMENTATION_SETTINGS == null) {
                SEGMENTATION_SETTINGS = [
                    SELECT DeveloperName, Points__c, Opportunity_Field__c, Field_Value__c, Comparison_Operator__c
                    FROM Segmentation_Setting__mdt
                    WHERE Active__c = TRUE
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

    public static Map<String, Set<String>> SEGMENTATION_SETTNGS_ACC_OPP_FIELDS {
        get {
            if (SEGMENTATION_SETTNGS_ACC_OPP_FIELDS == null) {
                SEGMENTATION_SETTNGS_ACC_OPP_FIELDS = new Map<String, Set<String>>();
                Set<String> oppFields = new Set<String>();
                Set<String> accFields = new Set<String>();
                for (String field : SEGMENTATION_SETTINGS_PER_FIELD.keySet()) {
                    if (field.contains('.')) {
                        List<String> fieldParts = field.split('\\.');
                        if (fieldParts[0] == Consts.SOBJECTS.API_NAME.ACCOUNT) {
                            accFields.add(fieldParts[1]);
                        } else {
                            oppFields.add(field);
                        }
                    } else {
                        oppFields.add(field);
                    }
                }
                SEGMENTATION_SETTNGS_ACC_OPP_FIELDS.put(Consts.SOBJECTS.API_NAME.OPPORTUNITY, oppFields);
                SEGMENTATION_SETTNGS_ACC_OPP_FIELDS.put(Consts.SOBJECTS.API_NAME.ACCOUNT, accFields);
            }
            return SEGMENTATION_SETTNGS_ACC_OPP_FIELDS;
        }
        private set;
    }

    @TestVisible
    private static void mockSegmentationSettings(Segmentation_Setting__mdt segmentSetting) {
        SEGMENTATION_SETTINGS_MOCK.add(segmentSetting);
    }
}