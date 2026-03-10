public without sharing class PublishHousingAllotmentController{
    public List<Room_Allotment__c> selRoomAllotment;
    public static Set<Id> roomAllotmentIds = new Set<Id>();
    public static String allotIds = '';

    // Constructor
    public PublishHousingAllotmentController(ApexPages.StandardSetController cntlr){
        selRoomAllotment = cntlr.getSelected(); //get selected records from account list view
        allotIds = '';
         for(Room_Allotment__c roomAllot : selRoomAllotment){
            roomAllotmentIds.add(roomAllot.Id);//build list of ids string concatenated with comma   
            allotIds += roomAllot.Id + ',';                      
          }
          allotIds = allotIds.removeEnd(','); 
    } 

    @AuraEnabled
    public static void publishUnpublishedAllotment(){
        try{
            List<String> tenantEmailAddress = new List<String>();
            List<Room_Allotment__c> allotmentsToPublish = new List<Room_Allotment__c>();

            String query = 'SELECT Id, Publish__c, Tenant__c,Tenant__r.Email, Room__c,(SELECT Id,Application__c FROM Room_Requests__r WHERE Status__c = \'Provisional Alloted\' ) FROM Room_Allotment__c WHERE Publish__c = false AND Active__c = true';
            if(!roomAllotmentIds.isEmpty()){
                query += ' AND Id IN:roomAllotmentIds';
            }

            List<Room_Allotment__c> allotments = Database.query(query);
            for (Room_Allotment__c eachAllotment : allotments){
                eachAllotment.Publish__c = true;
                if(eachAllotment.Tenant__r.Email != null){
                    tenantEmailAddress.add(eachAllotment.Tenant__r.Email);
                }
                allotmentsToPublish.add(eachAllotment);
            }

            if (!allotmentsToPublish.isEmpty()){
                createFeeAssignment(allotmentsToPublish);
                update allotmentsToPublish;
            }

            if(!tenantEmailAddress.isEmpty()){
				System.debug('tenantEmailAddress: ' + tenantEmailAddress);
                //sendProvisionalAllotmentEmail(tenantEmailAddress);
            }
        } catch (Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @testvisible
    private static void sendProvisionalAllotmentEmail(List<String> tenantEmailAddress){
        try{
			List<OrgWideEmailAddress> owea = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE DisplayName='Accommodation, FLAME University'];
            EmailTemplate emailTemplate = [SELECT Id,Subject, HtmlValue FROM EmailTemplate WHERE Name = 'To Inform Students About the Payment of Fees'];


            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
			if(!owea.isEmpty()) {
				mail.setOrgWideEmailAddressId(owea[0].Id);
			}
            mail.setToAddresses(tenantEmailAddress);
            mail.setSubject(emailTemplate.Subject);
            mail.setHtmlBody(emailTemplate.HtmlValue);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        } catch (Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }

    public static String createFeeAssignment(List<Room_Allotment__c> allotmentsToPublish){
        try{
            Map<Id, Id> roomRequestByContactId = new Map<Id, Id>();
			Set<Id> contactIds= new Set<Id>();
			List<Application__c> applicationsToUpdate = new List<Application__c>();

			List<Student_Service_Request_Application__c> studentServiceReq = [SELECT Id,Last_Date_To_Make_Payment__c FROM Student_Service_Request_Application__c WHERE RecordType.Name = 'Accommodation' AND Request_Start_Date__c < TOMORROW  AND Last_Date_To_Make_Payment__c > YESTERDAY ];

            for (Room_Allotment__c allotment : allotmentsToPublish){
				contactIds.add(allotment.Tenant__c);
                roomRequestByContactId.put(allotment.Room__c, allotment.Tenant__c);
            }

            Map<Id, rio_ed__PE_Pathway_Status__c> pathwayByContactId = new Map<Id, rio_ed__PE_Pathway_Status__c>();
            for (rio_ed__PE_Pathway_Status__c pathway : [SELECT rio_ed__My_Term__c, rio_ed__Program_Enrollment__r.hed__Contact__c
                                                         FROM rio_ed__PE_Pathway_Status__c
                                                         WHERE rio_ed__Program_Enrollment__r.hed__Contact__c IN:contactIds AND rio_ed__Program_Enrollment__r.hed__Enrollment_Status__c = 'Full-time' AND rio_ed__Status__c = 'Current' ORDER BY CreatedDate DESC]){
				if(pathwayByContactId.get(pathway.rio_ed__Program_Enrollment__r.hed__Contact__c)!= null)											
                	pathwayByContactId.put(pathway.rio_ed__Program_Enrollment__r.hed__Contact__c, pathway);
            }

            Map<Id, Ken_Room__c> roomToFeeTypeMap = new Map<Id, Ken_Room__c>();
            for (Ken_Room__c room : [SELECT Id, Room_Category__r.Year_2_Fee_Type__c,Room_Category__r.Name__c,Room_Category__r.Year_1_Fee_Type__c,Room_Category__r.Year_1_Fee_Type__r.Fee_Amount__c, Room_Category__r.Year_3_Fee_Type__c,Room_Category__r.FSP_Fee_Type__c
                                     FROM Ken_Room__c
                                     WHERE Id IN:roomRequestByContactId.keySet()]){
                roomToFeeTypeMap.put(room.Id, room);
            }

            List<K42_Cart_Default_Fee__c> feeAssignments = new List<K42_Cart_Default_Fee__c>();
            for (Room_Allotment__c allotment : allotmentsToPublish){
                Id contactId = allotment.Tenant__c;
                rio_ed__PE_Pathway_Status__c pathway = pathwayByContactId.get(contactId);
                Decimal contactTerm = (pathway != null) ? pathway.rio_ed__My_Term__c : null;

                Ken_Room__c room = roomToFeeTypeMap.get(allotment.Room__c);
                if (room != null ){
                    Id feeTypeId = null;
                    if (pathwayByContactId.get(contactId) !=null && pathwayByContactId.get(contactId).rio_ed__My_Term__c == 2){
                        feeTypeId = room.Room_Category__r.Year_2_Fee_Type__c;
                    } else if (pathwayByContactId.get(contactId) !=null && pathwayByContactId.get(contactId).rio_ed__My_Term__c == 5){
                        feeTypeId = room.Room_Category__r.Year_3_Fee_Type__c;
                    } else if(!allotment.Room_Requests__r.isEmpty() && allotment.Room_Requests__r[0].Application__c != null){
						feeTypeId = room.Room_Category__r.Year_1_Fee_Type__c;

						Application__c application = new Application__c();
						application.Id = allotment.Room_Requests__r[0].Application__c;
						if(room.Room_Category__r.Name__c == 'Type A Residence'){
							application.Type_of_Accommodation__c = 'A';
						}else if(room.Room_Category__r.Name__c == 'Type B Residence'){
							application.Type_of_Accommodation__c = 'B';
						}else{
							application.Type_of_Accommodation__c = 'C';
						}

						application.Housing_confirmed__c = 'YES';

						applicationsToUpdate.add(application);

					} else {
						feeTypeId = room.Room_Category__r.FSP_Fee_Type__c;
					}

                    // Proceed with fee assignment creation if fee type is not null
                    if (feeTypeId != null){
                        K42_Cart_Default_Fee__c feeAssignment = new K42_Cart_Default_Fee__c();
                        feeAssignment.Fee_Type_Id__c = feeTypeId;
                        feeAssignment.Housing_Allotment__c = allotment.Id;
                       // feeAssignment.Due_Date__c = studentServiceReq.isEmpty() ? null : studentServiceReq[0].Last_Date_To_Make_Payment__c;
                        feeAssignment.Due_Date__c = studentServiceReq.isEmpty() ? null : studentServiceReq[0].Last_Date_To_Make_Payment__c.date();
                        feeAssignments.add(feeAssignment);
                    }
                } else{
                    // Handle null room or term
                    System.debug('Room or term is null for Room Allotment Id: ' + allotment.Id);
                }
            }
			if(!feeAssignments.isEmpty()){
				update applicationsToUpdate;
			}
            if (!feeAssignments.isEmpty()){
                insert feeAssignments;
            }

            return 'Fee assignments created successfully.';
        } catch (Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }

    
    

    @AuraEnabled
    public static void removeProvisionalAllotment(){
        try{

            List<Room_Request__c> roomRequestsToUpdate = new List<Room_Request__c>();
            List<Room_Allotment__c> roomAllotmentToDeactivate = new List<Room_Allotment__c>();

            for (Room_Request__c eachProvisionalRoomReq : [SELECT Id, Room_Allotment__c, Status__c
                                                           FROM Room_Request__c
                                                           WHERE Status__c = 'Provisional Alloted' AND Room_Allotment__c != null]){
                eachProvisionalRoomReq.Status__c = 'Canceled';
                // eachProvisionalRoomReq.Room_Allotment__c = null;
                roomRequestsToUpdate.add(eachProvisionalRoomReq);

                Room_Allotment__c allotmentRecordToUpdate = new Room_Allotment__c(
                    Id = eachProvisionalRoomReq.Room_Allotment__c, 
                    Publish__c = false, 
                    Active__c = false
                );

                roomAllotmentToDeactivate.add(allotmentRecordToUpdate);

            }

            if (!roomAllotmentToDeactivate.isEmpty()){
                update roomAllotmentToDeactivate;
            }

            if (!roomRequestsToUpdate.isEmpty()){
                update roomRequestsToUpdate;
            }


        } catch (Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }

    // @AuraEnabled
    // public static String createFeeAssignment(List<Room_Allotment__c> allotmentsToPublish){
    //     try{
    //         // Step 1: Query PE Pathway Status records
    //         Set<Decimal> myTermValues = new Set<Decimal>();
    //         Map<Id, Id> roomRequestByContactId = new Map<Id, Id>();
    //         for (Room_Allotment__c allotment : allotmentsToPublish){
    //             roomRequestByContactId.put(allotment.Room__c, allotment.Tenant__c);
    //         }
    //         System.debug('roomRequestByContactId' + roomRequestByContactId);
    //         Map<Id, Ken_Room__c> roomToFeeTypeMap = new Map<Id, Ken_Room__c>();
    //         for (Ken_Room__c room : [SELECT Id, Room_Category__r.Year_2_Fee_Type__c, Room_Category__r.Year_3_Fee_Type__c
    //                                  FROM Ken_Room__c
    //                                  WHERE Id IN:roomRequestByContactId.keySet()]){
    //             roomToFeeTypeMap.put(room.Id, room);
    //         }
    //         System.debug('roomToFeeTypeMap' + roomToFeeTypeMap);
    //         list<Id> contactId = allotmentsToPublish.Tenant__c;
    //         for (rio_ed__PE_Pathway_Status__c pathway : [SELECT rio_ed__My_Term__c
    //                                                          FROM rio_ed__PE_Pathway_Status__c
    //                                                          WHERE rio_ed__Program_Enrollment__r.hed__Contact__c = :contactId AND rio_ed__Program_Enrollment__r.hed__Enrollment_Status__c = 'Full-time'
    //                                                          AND rio_ed__Status__c = 'Current'])
    //                                                          {
    //                                                             pathwayByStudentId.put(pathway.rio_ed__Program_Enrollment__r.hed__Contact__c,pathway);
    //                                                          }
    //         List<K42_Cart_Default_Fee__c> feeAssignments = new List<K42_Cart_Default_Fee__c>();
    //         for (Room_Allotment__c allotment : allotmentsToPublish){
    //                 if (room != null){
    //                     Id feeTypeId = null;
    //                     if (contactTerm == 2){
    //                         feeTypeId = room.Room_Category__r.Year_2_Fee_Type__c;
    //                     } else if (contactTerm == 5){
    //                         feeTypeId = room.Room_Category__r.Year_3_Fee_Type__c;
    //                     }
    //                     // Proceed with fee assignment creation if fee type is not null
    //                     if (feeTypeId != null){
    //                         K42_Cart_Default_Fee__c feeAssignment = new K42_Cart_Default_Fee__c();
    //                         feeAssignment.Fee_Type_Id__c = feeTypeId;
    //                         feeAssignment.Housing_Allotment__c = allotment.Id;
    //                         feeAssignments.add(feeAssignment);
    //                         System.debug('coming here 2 ');
    //                         System.debug('feeAssignment' + feeAssignment);
    //                         System.debug('feeAssignments' + feeAssignments);
    //                     }
    //                 } else{
    //                     // Handle null room
    //                     System.debug('Room is null for Room Allotment Id: ' + allotment.Id);
    //                 }
    //         }
    //         if (!feeAssignments.isEmpty()){
    //             insert feeAssignments;
    //             System.debug('feeAssignments' + feeAssignments);
    //         }
    //         return 'Fee assignments created successfully.';
    //     } catch (Exception e){
    //         throw new AuraHandledException(e.getMessage());
    //     }
    // }


  //  public static void testCoverage(){}

}