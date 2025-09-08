public class PicklistData {
    @AuraEnabled
    public String fieldLabel { get; set; }
    @AuraEnabled
    public List<String> values { get; set; }

    public PicklistData(String label, List<String> picklistValues) {
        this.fieldLabel = label;
        this.values = picklistValues;
    }
}