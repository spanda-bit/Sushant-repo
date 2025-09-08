public class PQT_CPQBundleCreationBatch implements Database.Batchable<String>, Database.Stateful, Database.AllowsCallouts {
    // Variables Stateful para mantener el estado entre ejecuciones
    private Id quoteId;
    private Id quoteSummaryId;
    private Map<String, PQT_DataWrappers.OptionPropertiesWrapper> countryProfessionalsMap;
    private Id eorServiceId;
    private Id profId;
    private Id profOptionId;
    private QuoteModel quote;
    private List<ProductModel> allproducts = new List<ProductModel>();

    public PQT_CPQBundleCreationBatch(Id qId, Map<String, PQT_DataWrappers.OptionPropertiesWrapper> aMap, Id qsId, Id eorId, Id pId, Id pOptId) {
        this.quoteId = qId;
        this.countryProfessionalsMap = aMap;
        this.quoteSummaryId = qsId;
        this.eorServiceId = eorId;
        this.profId = pId;
        this.profOptionId = pOptId;
    }

    public Iterable<String> start(Database.BatchableContext bc) {
        QuoteReader qReader = new QuoteReader();
        this.quote = qReader.read(this.quoteId);
        return countryProfessionalsMap.keySet();
    }

    public void execute(Database.BatchableContext bc, List<String> countries) {
        Map<String, PQT_DataWrappers.OptionPropertiesWrapper> countryChunkMap = new Map<String, PQT_DataWrappers.OptionPropertiesWrapper>();
        for(String countryCode : countries) {
            if (countryProfessionalsMap.containsKey(countryCode)) {
                countryChunkMap.put(countryCode, countryProfessionalsMap.get(countryCode));
            }
        }
        
        PQT_CPQBundleService bundleService = new PQT_CPQBundleService();
        List<ProductModel> preparedProducts = bundleService.createQuoteLines(
            this.quote, countryChunkMap, this.eorServiceId, this.profId, this.profOptionId
        );

        if (preparedProducts != null && !preparedProducts.isEmpty()) {
            this.allproducts.addAll(preparedProducts);
        }

        bundleService.updateQuoteSummaryResults(this.quoteSummaryId, this.quoteId);
    }

    public void finish(Database.BatchableContext bc) {
        if (this.quote != null && !this.allproducts.isEmpty()) {
            ProductAdder adder = new ProductAdder();
            adder.add(this.quote, this.allproducts, 0, this.quoteId);
        }
    }
}