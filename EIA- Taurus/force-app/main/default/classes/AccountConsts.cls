/**
 * @description       : Stores Account constants, lazy loading approach
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 11-12-2024
 * @last modified by  : Maciej Konczal
 **/
// hello test 123667787979
public class AccountConsts {
    public static final AccountConsts INSTANCE = new AccountConsts();

    public final String API_NAME = Account.sObjectType.getDescribe().getName();

    public final PricingModel PRICING_MODEL = new PricingModel();
    public final LifecycleStage LIFECYCLE_STAGE = new LifecycleStage();
    public final AccountType TYPE = new AccountType();

    public class PricingModel {
        public final String ENTERPRISE = 'Enterprise';
    }

    public class AccountType {
        public final String CLIENT = 'Client';
    }

    public class LifecycleStage {
        public final String GROWTH = 'Growth';
        public final String RETAIN = 'Retain';
    }
}