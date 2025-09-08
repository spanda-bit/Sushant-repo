/**
 * @description       :
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 12-10-2023
 * @last modified by  : Maciej Konczal
 **/
public class SObjectConsts {
    public static final SObjectConsts INSTANCE = new SObjectConsts(); 

    public final ApiName API_NAME = new ApiName();

    public class ApiName {
        public final String OPPORTUNITY = Consts.OPPORTUNITY.API_NAME;
        public final String ACCOUNT = Consts.ACCOUNT.API_NAME;
        public final String CUSTOMER_SEGMENTATION = Consts.CUSTOMER_SEGMENTATION.API_NAME;
    }
}