public with sharing class PQT_ProductAdder {
    public Id add(QuoteModel quote, List<ProductModel> products, Integer groupKey, Id qId) {
        PQT_BatchProductAdder b = new PQT_BatchProductAdder(quote, products, groupKey, qId);
        Id jId = Database.executeBatch(b, 50);
        return jId;
    }
}