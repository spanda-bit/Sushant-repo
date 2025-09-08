/**
 * @description       : Stores Survey Response constants, lazy loading approach
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 03-21-2024
 * @last modified by  : Maciej Konczal
 **/
public class SurveyResponseConsts {
    public static final SurveyResponseConsts INSTANCE = new SurveyResponseConsts();

    public final String API_NAME = Survey_Response__c.sObjectType.getDescribe().getName();

    public final Type TYPE = new Type();

    public class Type {
        public final String PROFESSIONAL_ONBOARDING = 'Professional Onboarding';
        public final String PROFESSIONAL_OFFBOARDING = 'Professional Offboarding';
        public final String POST_SERVICE = 'Post Service';
    }
}