public with sharing class QuickbooksInvoiceService {
    @AuraEnabled(cacheable=false)
    public static List<InvoiceLineCount> getAllInvoicesLast4Months() {
        String realmId = '123146497224549';
        String accessToken = '';
        Date todayDate = Date.today();
        Date pastDate = todayDate.addMonths(-4);
        
        DateTime pastDateTime = DateTime.newInstance(pastDate.year(), pastDate.month(), pastDate.day(), 0, 0, 0);
        DateTime nowDateTime = DateTime.now();
        
        String startDate = pastDateTime.format('yyyy-MM-dd');
        String endDate   = nowDateTime.format('yyyy-MM-dd');
        
        Integer maxResults = 500;  // or up to 1000
        Integer startPosition = 1;
        Integer totalCount = 0;
        List<InvoiceLineCount> result = new List<InvoiceLineCount>();

        do {
            String query = 'SELECT Id, TxnDate, Line FROM Invoice WHERE TxnDate >= \'' + startDate + '\' AND TxnDate <= \'' 
                            + endDate + '\' STARTPOSITION ' + startPosition + ' MAXRESULTS ' + maxResults;
            HttpRequest req = new HttpRequest();
            String endpoint = 'https://quickbooks.api.intuit.com/v3/company/' + realmId + '/query?query=' 
                              + EncodingUtil.urlEncode(query, 'UTF-8');
            req.setEndpoint(endpoint);
            req.setMethod('GET');
            req.setHeader('Authorization', 'Bearer ' + accessToken);
            req.setHeader('Accept', 'application/json');

            HttpResponse resp = new Http().send(req);
            if (resp.getStatusCode() != 200) {
                throw new AuraHandledException('Error: ' + resp.getStatusCode() + ' ' + resp.getBody());
            }

            // parse JSON
            Map<String,Object> body = (Map<String,Object>) JSON.deserializeUntyped(resp.getBody());
            Map<String,Object> queryResp = (Map<String,Object>) body.get('QueryResponse');
            if (queryResp == null) break;
            
            // First time, get totalCount if available
            if (totalCount == 0) {
                if (queryResp.containsKey('totalCount')) {
                    totalCount = (Integer) queryResp.get('totalCount');
                }
            }

            List<Object> invoices = (List<Object>) queryResp.get('Invoice');
            if (invoices == null || invoices.isEmpty()) {
                break;
            }
            
            for (Object invObj : invoices) {
                Map<String,Object> inv = (Map<String,Object>) invObj;
                String id = (String) inv.get('Id');
                String txnDate = (String) inv.get('TxnDate');
                List<Object> lines = (List<Object>) inv.get('Line');
                Integer lineCount = 0;
                if (lines != null) {
                    for (Object lineObj : lines) {
                        Map<String,Object> line = (Map<String,Object>) lineObj;
                        Object ln = line.get('LineNum');
                        Integer lineNumInt = null;
                        if (ln != null) {
                            // JSON numbers are usually parsed as Double
                            if (ln instanceof Integer) {
                                lineNumInt = (Integer) ln;
                            } else if (ln instanceof Long) {
                                lineNumInt = ((Long) ln).intValue();
                            } else if (ln instanceof Double) {
                                lineNumInt = ((Double) ln).intValue();
                            }
                        }

                        if (lineNumInt != null && lineNumInt > 0) {
                            lineCount++;
                        }
                    }
                }
                //Integer lineCount = (lines != null ? lines.size() : 0);
                result.add(new InvoiceLineCount(id, txnDate, lineCount));
            }

            // increment
            startPosition += maxResults;

        } while (maxResults != totalCount);

        return result;
    }

    public class InvoiceLineCount {
        @AuraEnabled public String invoiceId { get; set; }
        @AuraEnabled public String txnDate { get; set; }
        @AuraEnabled public Integer lineItemCount { get; set; }
        public InvoiceLineCount(String invId, String txndate1, Integer count) {
            invoiceId = invId;
            txnDate = txndate1;
            lineItemCount = count;
        }
    }
}