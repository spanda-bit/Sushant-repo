/**
 * @description       : Stores methods for Opportunity processes
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 01-11-2024
 * @last modified by  : Maciej Konczal
 **/
public with sharing class OpportunityTriggerService {
    public static Boolean OPPORTUNITY_TRIGGER_ENABLED = true;

    private static Account_Segments__c accountSegmentsRanges {
        get {
            if (accountSegmentsRanges == null) {
                accountSegmentsRanges = Account_Segments__c.getInstance();
            }
            return accountSegmentsRanges;
        }
        private set;
    }

    public enum COMPARISON_OPERATOR {
        EQUALS_IGNORE_CASE,
        CONTAINS_IGNORE_CASE
    }

    // EIA-3874 new Account segmentation process
    @future
    public static void calculateAccountSegmentation(Map<Id, Id> accountOppMap) {
        calculateAccountSegmentation(accountOppMap, false);
    }

    public static void calculateAccountSegmentation(Map<Id, Id> accountOppMap, Boolean canHaveMoreClosedWon) {
        Set<String> accFields = SegmentationSetingsService.SEGMENTATION_SETTNGS_ACC_OPP_FIELDS.get(
            Consts.SOBJECTS.API_NAME.ACCOUNT
        );
        Set<String> oppFields = SegmentationSetingsService.SEGMENTATION_SETTNGS_ACC_OPP_FIELDS.get(
            Consts.SOBJECTS.API_NAME.OPPORTUNITY
        );

        List<Account> accs = AccountSelector.getAccountsWithOppsDynamic(
            accountOppMap.keySet(),
            new Set<String>{ Consts.OPPORTUNITY.STAGE.CLOSED_WON },
            accFields,
            oppFields
        );

        List<Account> accsToUpdate = new List<Account>();
        for (Account acc : accs) {
            Id closedWonOppId = accountOppMap.get(acc.Id);
            Opportunity oppForCalc;
            if (canHaveMoreClosedWon) {
                for (Opportunity opp : acc.Opportunities) {
                    if (opp.Id == closedWonOppId) {
                        oppForCalc = opp;
                        break;
                    }
                }
            } else if (acc.Opportunities.size() == 1 && acc.Opportunities[0].Id == closedWonOppId) {
                oppForCalc = acc.Opportunities[0];
            }
            if (oppForCalc != null) {
                acc.Segmentation_Score__c = calculateSegment(acc, oppForCalc);
                acc.Customer_Lifecycle_Stage__c = getLifecycleStage(acc.Segmentation_Score__c);
                accsToUpdate.add(acc);
            }
        }

        // TODO: try catch and create a log in case of failure
        update accsToUpdate;
    }

    private static Decimal calculateSegment(Account acc, Opportunity opp) {
        // calc Account fields
        Decimal segmentationScore = 0;

        segmentationScore += addAccountPoints(acc);
        segmentationScore += addOpportunityPoints(opp);

        return segmentationScore;
    }

    private static Decimal addAccountPoints(Account acc) {
        Decimal accountPoints = 0;
        for (
            String accountField : SegmentationSetingsService.SEGMENTATION_SETTNGS_ACC_OPP_FIELDS.get(
                Consts.SOBJECTS.API_NAME.ACCOUNT
            )
        ) {
            String currentValue = (String) acc.get(accountField); // related objects from Account not handled now
            Map<String, Segmentation_Setting__mdt> settingMapping = SegmentationSetingsService.SEGMENTATION_SETTINGS_PER_FIELD.get(
                Consts.SOBJECTS.API_NAME.ACCOUNT +
                    '.' +
                    accountField // Account.field in the segmentation settings
            );
            accountPoints += addPoints(currentValue, settingMapping);
        }
        return accountPoints;
    }

    private static Decimal addOpportunityPoints(Opportunity opp) {
        Decimal oppPoints = 0;
        // calc Opportunity and related objects except Account
        for (
            String oppField : SegmentationSetingsService.SEGMENTATION_SETTNGS_ACC_OPP_FIELDS.get(
                Consts.SOBJECTS.API_NAME.OPPORTUNITY
            )
        ) {
            String currentValue = (String) getValueToCompare(oppField, opp); // only one level of parent object handled
            Map<String, Segmentation_Setting__mdt> settingMapping = SegmentationSetingsService.SEGMENTATION_SETTINGS_PER_FIELD.get(
                oppField
            );

            oppPoints += addPoints(currentValue, settingMapping);
        }
        return oppPoints;
    }

    private static Decimal addPoints(String currentValue, Map<String, Segmentation_Setting__mdt> settingMapping) {
        for (String val : settingMapping.keySet()) {
            Segmentation_Setting__mdt setting = settingMapping.get(val);
            COMPARISON_OPERATOR operator = String.isBlank(setting.Comparison_Operator__c)
                ? COMPARISON_OPERATOR.EQUALS_IGNORE_CASE
                : COMPARISON_OPERATOR.valueOf(setting.Comparison_Operator__c);
            if (compareValues(val, currentValue, operator)) {
                return setting.Points__c;
            }
        }
        return 0;
    }

    private static Boolean compareValues(String val, String currentValue, COMPARISON_OPERATOR comparisonOperator) {
        if (String.isBlank(currentValue)) {
            return String.isBlank(val);
        }
        if (COMPARISON_OPERATOR.EQUALS_IGNORE_CASE == comparisonOperator) {
            return currentValue.equalsIgnoreCase(val);
        } else if (COMPARISON_OPERATOR.CONTAINS_IGNORE_CASE == comparisonOperator) {
            return currentValue.containsIgnoreCase(val);
        }
        return false;
    }

    private static String getLifecycleStage(Decimal segmentationScore) {
        return segmentationScore > accountSegmentsRanges.Tier_2_Max_Points__c
            ? Consts.ACCOUNT.LIFECYCLE_STAGE.GROWTH
            : Consts.ACCOUNT.LIFECYCLE_STAGE.RETAIN;
    }

    private static Object getValueToCompare(String field, SObject sobj) {
        if (field.contains('.')) {
            List<String> fieldParts = field.split('\\.');
            return sobj.getSObject(fieldParts[0]).get(fieldParts[1]);
        }
        return sobj.get(field);
    }
}