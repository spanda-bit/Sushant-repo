/**
 * @description       :
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 02-16-2024
 * @last modified by  : Maciej Konczal
 **/
public class Consts {
    public static final OpportunityConsts OPPORTUNITY { 
        get {
            return OpportunityConsts.INSTANCE; 
        }
    }

    public static final AccountConsts ACCOUNT {
        get {
            return AccountConsts.INSTANCE;
        }
    }

    public static final SurveyResponseConsts SURVEY_RESPONSE {
        get {
            return SurveyResponseConsts.INSTANCE;
        }
    }

    public static final CustomerSegmentConsts CUSTOMER_SEGMENTATION {
        get {
            return CustomerSegmentConsts.INSTANCE;
        }
    }

    public static final SObjectConsts SOBJECTS { // SOBJECT reserved
        get {
            return SObjectConsts.INSTANCE;
        }
    }
}