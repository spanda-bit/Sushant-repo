public class OptionPropertiesWrapper {
	public String countryCode;
    public List<Pay> payOfProfessionals;
    
    public Class Pay{
        public Decimal basePay;
    	public Decimal variablePay;
        public Decimal quantity;
    }
}