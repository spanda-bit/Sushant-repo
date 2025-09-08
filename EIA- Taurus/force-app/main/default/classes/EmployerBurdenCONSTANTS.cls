/**
 * @description Holds constant values for Employer Burden calculations to prevent magic strings.
 */
public with sharing class EmployerBurdenCONSTANTS {

    //--- Map & General Keys ---//
    public static final String KEY_STATUS = 'status';
    public static final String KEY_MESSAGE = 'message';
    public static final String KEY_API = 'API';
    public static final String KEY_SELECTED_VALUE = 'SELECTED_VALUE';
    public static final String KEY_CALCULATION_ID = 'calculationId';
    public static final String KEY_LABEL = 'label';
    public static final String KEY_VALUE = 'value';
    public static final String KEY_CALCULATION = 'calculation';
    public static final String KEY_COMPONENTS = 'components';

    //--- Status Values ---//
    public static final String STATUS_ERROR = 'error';
    public static final String STATUS_SUCCESS = 'success';

    //--- Messages ---//
    public static final String MSG_MISSING_INPUTS = 'Country and Annual Salary are required.';
    public static final String MSG_QUERY_ERROR = 'Error querying components: ';
    public static final String MSG_CALCULATION_SUCCESS = 'Calculation done and saved';
    public static final String MSG_DECIMAL_CONVERSION_ERROR = 'Error converting field to Decimal: ';
    
    //--- SObject API Names ---//
    public static final String SOBJ_EMPLOYER_BURDEN_COMPONENT = 'Employer_Burden_Component__c';
    public static final String SOBJ_EMPLOYER_BURDEN_CALCULATION = 'Employer_Burden_Calculation__c';
    public static final String SOBJ_CALCULATION_COMPONENT = 'Calculation_Component__c';
    public static final String SOBJ_COUNTRY = 'Country__c';
    public static final String SOBJ_EMPLOYER_BURDEN_SUB_TERRITORY = 'Employer_Burden_Sub_Territory__c';

    //--- Field API Names ---//
    public static final String FLD_IRREGULAR_VAR_INCOME = 'Irregular_Variable_income_incl_bonus__c';
    public static final String FLD_PENSION_PREMIUM = 'Pension_Premium__c';
    public static final String FLD_HEALTH_INSURANCE = 'Has_compulsory_health_insurance__c';
    public static final String FLD_RESIDENCY_STATUS = 'Residency_Status__c';
    public static final String FLD_AGE_BRACKET = 'Age_Bracket__c';
    public static final String FLD_SUPPLEMENTAL_PENSION = 'Supplemental_Pension_Plan_pillar_II__c';
    public static final String FLD_EMPLOYMENT_AGREEMENT = 'Employment_Agreement__c';
    public static final String FLD_APPLIES_TO = 'Applies_to__c';
    public static final String FLD_REF_CALC_GROUP = 'Reference_Calculation_Group__c';
    public static final String FLD_REF_CALC_LOGIC = 'Reference_Calculation_Logic__c';
    public static final String FLD_CALC_GROUP_NAME = 'Calculation_Group_Name__c';
    public static final String FLD_COUNTRY = 'Country__c';
    public static final String FLD_SUB_TERRITORY = 'Employer_Burden_Sub_Territory__c';

    //--- Calculation Logic Strings ---//
    public static final String LOGIC_USE_GROUP_AS_INCOME = 'Use Group Cost as Applicable Income';
    public static final String LOGIC_ADD_GROUP_TO_INCOME = 'Add Group Cost to Applicable Income';
    public static final String LOGIC_SUBTRACT_GROUP_FROM_CAP = 'Subtract Group Value from Band Cap';

    //--- Applies To Picklist Values ---//
    public static final String APPLIES_TO_VARIABLE = 'Variable';
    public static final String APPLIES_TO_BASE = 'Base';
    public static final String APPLIES_TO_BASE_AND_VARIABLE = 'Base + Variable';
    public static final String APPLIES_TO_PENSION = 'Pension';

    //--- Group Name Suffixes ---//
    public static final String SUFFIX_COST = '_COST';
    public static final String SUFFIX_APPLICABLE_INCOME = '_APPL_INC';
}