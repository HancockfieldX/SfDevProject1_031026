@isTest
global class CDSClaimDataMock implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {                
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        String claimDataJson = 
    	'['+
		'    {'+
		'        "id": "1",'+
		'        "Claim_ID": 164106,'+
		'        "Company": "SFPC",'+
		'        "ClaimNum": "claim0",'+
		'        "Master_Company": "09",'+
		'        "Policy_Symbol": "PTH",'+
		'        "Policy_Number": "1301351",'+
		'        "Policy_Module": "04",'+
		'        "Policy_Location": "00",'+
		'        "Property_Address": "501 GRISSHOLM ST",'+
		'        "Property_City": "MACCLENNY",'+
		'        "Property_State": "FL",'+
		'        "Property_ZIP": "32063",'+
		'        "Loss_Date": "10/23/2019",'+
		'        "Report_Date": "11/12/2019",'+
		'        "Claim_Added": "11/12/2019",'+
		'        "Adjuster_Assigned": "6/23/2021",'+
		'        "Claim_Accepted_Date": "1/1/0001",'+
		'        "ClAIM_ASSIGN_NOTES_DATETIME": "1/1/0001",'+
		'        "Loss_Type": "WIND",'+
		'        "Description": "MS. FARMERS ROOF NEEDS TO BE REPLACED. IT IS CAVING IN CAUSING A SPLIT IN HER LIVING ROOM WHERE SHE CAN SEE THE INSULATION. AS OF NOW, THERE IS NO WATER DAMAGE OR CONTENT DAMAGE. THE MORTGAGE COMPANY IS MIDLAND MORTGAGE. 2121",'+
		'        "Catcode": "          ",'+
		'        "Claim_Assignment_Status": "Assigned",'+
		'        "XWind": "N",'+
		'        "Loss_Severity": "3",'+
		'        "CLAIM_ASSIGN_NOTES": null,'+
		'        "CLAIM_ASSIGN_NOTES_USERID": null,'+
		'        "ReserveAmount": 3333.0000,'+
		'        "ReserveChangeNotes": null,'+
		'        "Claim_Contacts": ['+
		'            {'+
		'                "$id": "2",'+
		'                "Claim_Contact_ID": 420386,'+
		'                "FK_Claim_ID": 164106,'+
		'                "Contact_Type": "AltContact",'+
		'                "First_Name": "ROBIN FARMER",'+
		'                "Last_Name": "",'+
		'                "Address": "",'+
		'                "City": "",'+
		'                "State": "",'+
		'                "ZIP": "",'+
		'                "Home_Phone": "(850)521-0742",'+
		'                "Work_Phone": "",'+
		'                "Cell_Phone": "(904)562-8579",'+
		'                "Email": "dsun@pmains.com",'+
		'                "Contact_Notes": "",'+
		'                "Middle_Name": null,'+
		'                "Claimant_Type": null'+
		'            },'+
		'            {'+
		'                "$id": "3",'+
		'                "Claim_Contact_ID": 420387,'+
		'                "FK_Claim_ID": 164106,'+
		'                "Contact_Type": "Insured",'+
		'                "First_Name": "EUGENE",'+
		'                "Last_Name": "FARMER",'+
		'                "Address": "111 test street",'+
		'                "City": "MACCLENNY",'+
		'                "State": "FL",'+
		'                "ZIP": "32063",'+
		'                "Home_Phone": "(850)521-0742",'+
		'                "Work_Phone": "",'+
		'                "Cell_Phone": "(850)9803439",'+
		'                "Email": "dsun@pmains.com",'+
		'                "Contact_Notes": "",'+
		'                "Middle_Name": null,'+
		'                "Claimant_Type": null'+
		'            },'+
		'            {'+
		'                "$id": "4",'+
		'                "Claim_Contact_ID": 420388,'+
		'                "FK_Claim_ID": 164106,'+
		'                "Contact_Type": "Claimant",'+
		'                "First_Name": "EUGENE",'+
		'                "Last_Name": "FARMER",'+
		'                "Address": "111 test street",'+
		'                "City": "MACCLENNY",'+
		'                "State": "FL",'+
		'                "ZIP": "32063",'+
		'                "Home_Phone": "",'+
		'                "Work_Phone": "",'+
		'                "Cell_Phone": "",'+
		'                "Email": "dsun@pmains.com",'+
		'                "Contact_Notes": "",'+
		'                "Middle_Name": null,'+
		'                "Claimant_Type": null'+
		'            }'+
		'        ],'+
		'        "Claim_Data_Prior_Claims": ['+
		'            {'+
		'                "$id": "5",'+
		'                "PriorClaim_ID": 64396,'+
		'                "FK_Claim_ID": 164106,'+
		'                "Prior_Claim_Number": "120100026806",'+
		'                "Prior_Claim_Loss_Description": "HAIL",'+
		'                "Prior_Claim_Total_Incurred": 5145.9300,'+
		'                "Prior_Claim_CatCode": "",'+
		'                "Prior_Claim_LossDate": "2018-03-20T00:00:00"'+
		'            }'+
		'        ],'+
		'        "Claim_Notes": []'+
		'    }'+
		']';
        
          String claimDataJson1 = 
    	'['+
		'    {'+
		'        "id": "1",'+
		'        "Claim_ID": 164106,'+
		'        "AssignmentID": 164106,'+
		'        "Company": "SFPC",'+
		'        "ClaimNum": "claim1",'+
		'        "Master_Company": "09",'+
		'        "Policy_Symbol": "PTH",'+
		'        "Policy_Number": "1301351",'+
		'        "Policy_Module": "04",'+
		'        "Policy_Location": "00",'+
		'        "Property_Address": "501 GRISSHOLM ST",'+
		'        "Property_City": "MACCLENNY",'+
		'        "Property_State": "FL",'+
		'        "Property_ZIP": "32063",'+
		'        "Loss_Date": "10/23/2019",'+
		'        "Report_Date": "11/12/2019",'+
		'        "Claim_Added": "11/12/2019",'+
		'        "Adjuster_Assigned": "6/23/2021",'+
		'        "Claim_Accepted_Date": "1/1/0001",'+
		'        "ClAIM_ASSIGN_NOTES_DATETIME": "1/1/0001",'+
		'        "Loss_Type": "WIND",'+
		'        "Description": "MS. FARMERS ROOF NEEDS TO BE REPLACED. IT IS CAVING IN CAUSING A SPLIT IN HER LIVING ROOM WHERE SHE CAN SEE THE INSULATION. AS OF NOW, THERE IS NO WATER DAMAGE OR CONTENT DAMAGE. THE MORTGAGE COMPANY IS MIDLAND MORTGAGE. 2121",'+
		'        "Catcode": "          ",'+
		'        "Claim_Assignment_Status": "Assigned",'+
		'        "XWind": "N",'+
		'        "Loss_Severity": "3",'+
		'        "CLAIM_ASSIGN_NOTES": null,'+
		'        "CLAIM_ASSIGN_NOTES_USERID": null,'+
		'        "ReserveAmount": 3333.0000,'+
		'        "ReserveChangeNotes": null,'+
        '        "Claim_Data": {'+
		'        "Claim_ID": 164106,'+
		'        "ClaimNum": "120100036666",'+
		'        "AssignmentID": 164106,'+
		'        "Company": "SFPC",'+
		'        "Claim_Contacts": '+
		'            [{'+
		'                "$id": "2",'+
		'                "Claim_Contact_ID": 420386,'+
		'                "FK_Claim_ID": 164106,'+
		'                "Contact_Type": "AltContact",'+
		'                "First_Name": "ROBIN FARMER",'+
		'                "Last_Name": "",'+
		'                "Address": "",'+
		'                "City": "",'+
		'                "State": "",'+
		'                "ZIP": "",'+
		'                "Home_Phone": "(850)521-0742",'+
		'                "Work_Phone": "",'+
		'                "Cell_Phone": "(904)562-8579",'+
		'                "Email": "dsun@pmains.com",'+
		'                "Contact_Notes": "",'+
		'                "Middle_Name": null,'+
		'                "Claimant_Type": null'+
		'            }]'+
            '            },'+
		'        "Claim_Contacts": '+
		'            {'+
		'                "$id": "2",'+
		'                "Claim_Contact_ID": 420386,'+
		'                "FK_Claim_ID": 164106,'+
		'                "Contact_Type": "AltContact",'+
		'                "First_Name": "ROBIN FARMER",'+
		'                "Last_Name": "",'+
		'                "Address": "",'+
		'                "City": "",'+
		'                "State": "",'+
		'                "ZIP": "",'+
		'                "Home_Phone": "(850)521-0742",'+
		'                "Work_Phone": "",'+
		'                "Cell_Phone": "(904)562-8579",'+
		'                "Email": "dsun@pmains.com",'+
		'                "Contact_Notes": "",'+
		'                "Middle_Name": null,'+
		'                "Claimant_Type": null'+
		'            },'+
		'        "Claim_Data_Prior_Claims": ['+
		'            {'+
		'                "$id": "5",'+
		'                "PriorClaim_ID": 64396,'+
		'                "FK_Claim_ID": 164106,'+
		'                "Prior_Claim_Number": "120100026806",'+
		'                "Prior_Claim_Loss_Description": "HAIL",'+
		'                "Prior_Claim_Total_Incurred": 5145.9300,'+
		'                "Prior_Claim_CatCode": "",'+
		'                "Prior_Claim_LossDate": "2018-03-20T00:00:00"'+
		'            }'+
		'        ],'+
		'        "Claim_Notes": []'+
		'    },'+
              '    {'+
		'        "id": "1",'+
		'        "Claim_ID": 164107,'+
		'        "AssignmentID": 164107,'+
		'        "Company": "SFPC",'+
		'        "ClaimNum": "120100036660",'+
		'        "Master_Company": "09",'+
		'        "Policy_Symbol": "PTH",'+
		'        "Policy_Number": "1301351",'+
		'        "Policy_Module": "04",'+
		'        "Policy_Location": "00",'+
		'        "Property_Address": "501 GRISSHOLM ST",'+
		'        "Property_City": "MACCLENNY",'+
		'        "Property_State": "FL",'+
		'        "Property_ZIP": "32063",'+
		'        "Claim_Added": "11/12/2019",'+
		'        "Adjuster_Assigned": "6/23/2021",'+
		'        "Claim_Accepted_Date": "1/1/0001",'+
		'        "ClAIM_ASSIGN_NOTES_DATETIME": "1/1/0001",'+
		'        "Loss_Type": "WIND",'+
		'        "Description": "MS. FARMERS ROOF NEEDS TO BE REPLACED. IT IS CAVING IN CAUSING A SPLIT IN HER LIVING ROOM WHERE SHE CAN SEE THE INSULATION. AS OF NOW, THERE IS NO WATER DAMAGE OR CONTENT DAMAGE. THE MORTGAGE COMPANY IS MIDLAND MORTGAGE. 2121",'+
		'        "Catcode": "          ",'+
		'        "Claim_Assignment_Status": "Assigned",'+
		'        "XWind": "N",'+
		'        "Loss_Severity": "3",'+
		'        "CLAIM_ASSIGN_NOTES": null,'+
		'        "CLAIM_ASSIGN_NOTES_USERID": null,'+
		'        "ReserveAmount": 3333.0000,'+
		'        "ReserveChangeNotes": null,'+
        '        "Claim_Data": {'+
		'        "Claim_ID": 164106,'+
		'        "ClaimNum": "120100036666",'+
		'        "Company": "SFIC",'+
		'        "AssignmentID": 164106,'+
		'        "Loss_Date": "10/23/2019",'+
		'        "Report_Date": "11/12/2019",'+
		'        "Claim_Contacts": '+
		'            [{'+
		'                "$id": "2",'+
		'                "Claim_Contact_ID": 420386,'+
		'                "FK_Claim_ID": 164106,'+
		'                "Contact_Type": "AltContact",'+
		'                "First_Name": "ROBIN FARMER",'+
		'                "Last_Name": "",'+
		'                "Address": "",'+
		'                "City": "",'+
		'                "State": "",'+
		'                "ZIP": "",'+
		'                "Home_Phone": "(850)521-0742",'+
		'                "Work_Phone": "",'+
		'                "Cell_Phone": "(904)562-8579",'+
		'                "Email": "dsun@pmains.com",'+
		'                "Contact_Notes": "",'+
		'                "Middle_Name": null,'+
		'                "Claimant_Type": null'+
		'            }]'+
            '            },'+
		'        "Claim_Contacts": '+
		'            {'+
		'                "$id": "2",'+
		'                "Claim_Contact_ID": 420386,'+
		'                "FK_Claim_ID": 164106,'+
		'                "Contact_Type": "AltContact",'+
		'                "First_Name": "ROBIN FARMER",'+
		'                "Last_Name": "",'+
		'                "Address": "",'+
		'                "City": "",'+
		'                "State": "",'+
		'                "ZIP": "",'+
		'                "Home_Phone": "(850)521-0742",'+
		'                "Work_Phone": "",'+
		'                "Cell_Phone": "(904)562-8579",'+
		'                "Email": "dsun@pmains.com",'+
		'                "Contact_Notes": "",'+
		'                "Middle_Name": null,'+
		'                "Claimant_Type": null'+
		'            },'+
		'        "Claim_Data_Prior_Claims": ['+
		'            {'+
		'                "$id": "5",'+
		'                "PriorClaim_ID": 64396,'+
		'                "FK_Claim_ID": 164106,'+
		'                "Prior_Claim_Number": "120100026806",'+
		'                "Prior_Claim_Loss_Description": "HAIL",'+
		'                "Prior_Claim_Total_Incurred": 5145.9300,'+
		'                "Prior_Claim_CatCode": "",'+
		'                "Prior_Claim_LossDate": "2018-03-20T00:00:00"'+
		'            }'+
		'        ],'+
		'        "Claim_Notes": []'+
		'    },'+
              '    {'+
		'        "id": "1",'+
		'        "Claim_ID": 164108,'+
		'        "AssignmentID": 164108,'+
		'        "Company": "CPIC",'+
		'        "ClaimNum": "120100036666",'+
		'        "Master_Company": "09",'+
		'        "Policy_Symbol": "PTH",'+
		'        "Policy_Number": "1301351",'+
		'        "Policy_Module": "04",'+
		'        "Policy_Location": "00",'+
		'        "Property_Address": "501 GRISSHOLM ST",'+
		'        "Property_City": "MACCLENNY",'+
		'        "Property_State": "FL",'+
		'        "Property_ZIP": "32063",'+
		'        "Loss_Date": "10/23/2019",'+
		'        "Report_Date": "11/12/2019",'+
		'        "Claim_Added": "11/12/2019",'+
		'        "Adjuster_Assigned": "6/23/2021",'+
		'        "Claim_Accepted_Date": "1/1/0001",'+
		'        "ClAIM_ASSIGN_NOTES_DATETIME": "1/1/0001",'+
		'        "Loss_Type": "WIND",'+
		'        "Description": "MS. FARMERS ROOF NEEDS TO BE REPLACED. IT IS CAVING IN CAUSING A SPLIT IN HER LIVING ROOM WHERE SHE CAN SEE THE INSULATION. AS OF NOW, THERE IS NO WATER DAMAGE OR CONTENT DAMAGE. THE MORTGAGE COMPANY IS MIDLAND MORTGAGE. 2121",'+
		'        "Catcode": "          ",'+
		'        "Claim_Assignment_Status": "Assigned",'+
		'        "XWind": "N",'+
		'        "Loss_Severity": "3",'+
		'        "CLAIM_ASSIGN_NOTES": null,'+
		'        "CLAIM_ASSIGN_NOTES_USERID": null,'+
		'        "ReserveAmount": 3333.0000,'+
		'        "ReserveChangeNotes": null,'+
        '        "Claim_Data": {'+
		'        "Claim_ID": 164106,'+
		'        "AssignmentID": 164106,'+
		'        "ClaimNum": "120100036666",'+
		'        "Company": "SFIC",'+
		'        "Claim_Contacts": '+
		'            [{'+
		'                "$id": "2",'+
		'                "Claim_Contact_ID": 420386,'+
		'                "FK_Claim_ID": 164106,'+
		'                "Contact_Type": "AltContact",'+
		'                "First_Name": "ROBIN FARMER",'+
		'                "Last_Name": "",'+
		'                "Address": "",'+
		'                "City": "",'+
		'                "State": "",'+
		'                "ZIP": "",'+
		'                "Home_Phone": "(850)521-0742",'+
		'                "Work_Phone": "",'+
		'                "Cell_Phone": "(904)562-8579",'+
		'                "Email": "dsun@pmains.com",'+
		'                "Contact_Notes": "",'+
		'                "Middle_Name": null,'+
		'                "Claimant_Type": null'+
		'            }]'+
            '            },'+
		'        "Claim_Contacts": '+
		'            {'+
		'                "$id": "2",'+
		'                "Claim_Contact_ID": 420386,'+
		'                "FK_Claim_ID": 164106,'+
		'                "Contact_Type": "AltContact",'+
		'                "First_Name": "ROBIN FARMER",'+
		'                "Last_Name": "",'+
		'                "Address": "",'+
		'                "City": "",'+
		'                "State": "",'+
		'                "ZIP": "",'+
		'                "Home_Phone": "(850)521-0742",'+
		'                "Work_Phone": "",'+
		'                "Cell_Phone": "(904)562-8579",'+
		'                "Email": "dsun@pmains.com",'+
		'                "Contact_Notes": "",'+
		'                "Middle_Name": null,'+
		'                "Claimant_Type": null'+
		'            },'+
		'        "Claim_Data_Prior_Claims": ['+
		'            {'+
		'                "$id": "5",'+
		'                "PriorClaim_ID": 64396,'+
		'                "FK_Claim_ID": 164106,'+
		'                "Prior_Claim_Number": "120100026806",'+
		'                "Prior_Claim_Loss_Description": "HAIL",'+
		'                "Prior_Claim_Total_Incurred": 5145.9300,'+
		'                "Prior_Claim_CatCode": "",'+
		'                "Prior_Claim_LossDate": "2018-03-20T00:00:00"'+
		'            }'+
		'        ],'+
		'        "Claim_Notes": []'+
		'    }'+
		']';
        
        res.setBody(claimDataJson1);
        res.setStatusCode(200);
        return res;
    }
}