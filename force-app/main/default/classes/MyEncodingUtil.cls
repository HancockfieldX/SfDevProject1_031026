public class MyEncodingUtil
{
	// Security key must be 16 characters string
	public static String key='kas!h@21YY56utam';
    
	public static String encodeString(String encodingString)
	{
		Blob blobData = Crypto.encryptWithManagedIV('AES128', Blob.valueOf(key), Blob.valueOf(encodingString));
		return EncodingUtil.base64Encode(blobData);
	}
	public static String decodeString(String str)
	{
		Blob blobData = EncodingUtil.base64Decode(str);		
		Blob decryptedBlob = Crypto.decryptWithManagedIV('AES128', Blob.valueOf(key), blobData);		
		return decryptedBlob.toString();   
	}

	 // Wrapper for Flow input
	 public class DecodeRequest {
        @InvocableVariable(required=true)
        public String encodedValue;
    }

    // Flow-accessible method
    @InvocableMethod(label='Decode Base64 String' description='Decodes an AES128-encoded Base64 string')
    public static List<String> decodeForFlow(List<DecodeRequest> requests) {
        List<String> decodedList = new List<String>();
        for (DecodeRequest req : requests) {
            if (String.isNotBlank(req.encodedValue)) {
                try {
                    decodedList.add(decodeString(req.encodedValue));
                } catch (Exception e) {
                    decodedList.add(null);
                }
            } else {
                decodedList.add(null);
            }
        }
        return decodedList;
    }
}