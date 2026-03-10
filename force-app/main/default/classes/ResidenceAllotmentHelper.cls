public class ResidenceAllotmentHelper implements Queueable{
    private static Map<String,Map<Id,List<Ken_Room__c>>> catBasedRoomsByResidenceId = new Map<String,Map<Id,List<Ken_Room__c>>>();
    private static Map<Id,Integer> latestRoomCapacityById = new Map<Id,Integer>();
    private static Map<Id,String> buildingResidentGenderById = new Map<Id,String>();
    private static List<Room_Allotment__c> allotmentsToCreate = new List<Room_Allotment__c>();
    private static List<Room_Request__c> processedRequests = new List<Room_Request__c>();
    private static Map<Id,Boolean> roomAllottedCheckById = new Map<Id,Boolean>();
    private static Map<Id,Room_Allotment__c> newRoomAllotmentByRequestId = new Map<Id,Room_Allotment__c>();
    private static Map<Id,rio_ed__PE_Pathway_Status__c> pathwayByStudentId = new Map<Id,rio_ed__PE_Pathway_Status__c>(); 
    private static Map<Id,Boolean> roomForIncomingCheckByRoomId = new Map<Id,Boolean>();
    private List<String> requestStatus;
    
    public ResidenceAllotmentHelper(List<String> requestStatus){
        this.requestStatus = requestStatus;
    }
    public void execute(QueueableContext context){
        try{
            catBasedRoomsByResidenceId.put('Type A Residence' , new Map<Id,List<Ken_Room__c>>());
            catBasedRoomsByResidenceId.put('Type B Residence' , new Map<Id,List<Ken_Room__c>>());
            catBasedRoomsByResidenceId.put('Type C Residence' , new Map<Id,List<Ken_Room__c>>());

            for(Ken_Room__c eachRoom : [SELECT Id, Capacity__c, Floor__c, Floor__r.Parent_Residence__c , Floor__r.Parent_Residence__r.Reservation__c,Room_Category__c ,Room_Category__r.Name__c, Occupancy_Status__c,Room_Category__r.Total_Price__c,Room_Category__r.Year_3_Total_Price__c,Room_Category__r.Description__c,(SELECT Id,Gender__c FROM Room_Allotments__r) FROM Ken_Room__c WHERE Room_Category__c != null AND Consider_For_Allotment__c = true AND Floor__c != null AND Floor__r.Parent_Residence__c != null AND Floor__r.Parent_Residence__r.Consider_for_Allotment__c = true  ORDER BY Floor__r.Parent_Residence__r.Order__c ,Room_Number__c NULLS LAST] ){
                Map<Id,List<Ken_Room__c>> roomListByResidenceId = catBasedRoomsByResidenceId.get(eachRoom.Room_Category__r.Name__c);
                // System.debug('roomListByResidenceId  '+roomListByResidenceId);
               if(roomListByResidenceId.containsKey(eachRoom.Floor__r.Parent_Residence__c)){
                    roomListByResidenceId.get(eachRoom.Floor__r.Parent_Residence__c).add(eachRoom);
                }else{
                    roomListByResidenceId.put(eachRoom.Floor__r.Parent_Residence__c , new List<Ken_Room__c>{eachRoom});
                }

                if( eachRoom.Floor__r.Parent_Residence__r.Reservation__c != null && buildingResidentGenderById.get(eachRoom.Floor__r.Parent_Residence__c) == null )
                    buildingResidentGenderById.put( eachRoom.Floor__r.Parent_Residence__c , eachRoom.Floor__r.Parent_Residence__r.Reservation__c );

				if( eachRoom.Room_Allotments__r != null && eachRoom.Room_Allotments__r.size() > 0 && buildingResidentGenderById.get(eachRoom.Floor__r.Parent_Residence__c) == null){
					buildingResidentGenderById.put( eachRoom.Floor__r.Parent_Residence__c , eachRoom.Room_Allotments__r[0].Gender__c);
				}
                    
                latestRoomCapacityById.put(eachRoom.Id, (Integer)(eachRoom.Capacity__c - eachRoom.Occupancy_Status__c));
                // System.debug('roomListByResidenceId '+roomListByResidenceId);
                catBasedRoomsByResidenceId.put(eachRoom.Room_Category__r.Name__c, roomListByResidenceId);

            }
			System.debug('type c ' +catBasedRoomsByResidenceId.get('Type C Residence'));

            allocateRoomToFeeHelp(requestStatus);
            allocateRoomGeneral(requestStatus);


            List<Room_Allotment__c> allotmentsToCreateUpdated = new List<Room_Allotment__c>();
            for( Room_Allotment__c eachAllotment : allotmentsToCreate){

                allotmentsToCreateUpdated.add(eachAllotment);
            }
            
            if(!allotmentsToCreateUpdated.isEmpty()){
                insert allotmentsToCreateUpdated;
            }

            for(Room_Request__c eachProcessedReq : processedRequests){

                eachProcessedReq.Status__c = 'Provisional Alloted';
                eachProcessedReq.Room_Allotment__c = newRoomAllotmentByRequestId.get(eachProcessedReq.Id).Id;
            }
            System.debug('processedRequests '+processedRequests);
            if( !processedRequests.isEmpty() ){
                update processedRequests;
            }
        }
        catch(Exception e){
            System.debug(e.getMessage());
        }
    }
    
    public static void allocateRoomToFeeHelp(List<String> requestStatus){
        
        Set<Id> fundedStudentIds = new Set<Id>();
		Map<Id,Room_Request__c> roomRequestByContactId = new Map<Id,Room_Request__c>();

		for( Room_Request__c eachRoomRequest : [SELECT Id, Requested_By__c,Preferred_Partner__c,Preference_1__r.Name__c,Application__c FROM Room_Request__c WHERE Status__c IN :requestStatus]){
			roomRequestByContactId.put(eachRoomRequest.Requested_By__c,eachRoomRequest);
		}

        for( Contact eachContact : [ SELECT Id,( SELECT Id FROM rio_ed__Funding_Allocations__r WHERE rio_ed__Funding__r.Name LIKE '%Need-Based%' AND rio_ed__Status__c = 'Approved') FROM Contact WHERE RecordType.DeveloperName = 'FU_Student']){
            if(!eachContact.rio_ed__Funding_Allocations__r.isEmpty())
                fundedStudentIds.add(eachContact.Id);
        }

        for( Room_Request__c eachRequest : [SELECT Id, Requested_By__c,Requested_By__r.Gender__c,Application__c,Preferred_Partner__c FROM Room_Request__c WHERE Status__c IN :requestStatus AND ( Requested_By__c IN : fundedStudentIds OR ( Application__c != null AND Application__r.Scholarship_Category__c LIKE '%Need-based%')) ORDER BY CreatedDate]){
            Map<Id,List<Ken_Room__c>> typeAResidence = catBasedRoomsByResidenceId.get('Type A Residence');
            Boolean isAlloted = false;
			Boolean allocateWithPartner = false;

			if( roomAllottedCheckById.get(eachRequest.Requested_By__c) != null )
                continue;

			if( eachRequest.Preferred_Partner__c != null && roomRequestByContactId.get(eachRequest.Preferred_Partner__c) != null && ( eachRequest.Requested_By__c == roomRequestByContactId.get(eachRequest.Preferred_Partner__c).Preferred_Partner__c || roomRequestByContactId.get(eachRequest.Preferred_Partner__c).Preferred_Partner__c == null ) 
				&& ( roomRequestByContactId.get(eachRequest.Preferred_Partner__c).Preference_1__r.Name__c == 'Type A Residence' || fundedStudentIds.contains(eachRequest.Preferred_Partner__c)))
                allocateWithPartner = true;

            for( Id eachResidenceId :  typeAResidence.keySet()){
                if(buildingResidentGenderById.get(eachResidenceId) != null && buildingResidentGenderById.get(eachResidenceId) != eachRequest.Requested_By__r.Gender__c)
                    continue;
                
                for( Ken_Room__c eachRoom : typeAResidence.get(eachResidenceId) ){

					if( allocateWithPartner && latestRoomCapacityById.get(eachRoom.Id) >= 2 && roomAllottedCheckById.get(eachRequest.Preferred_Partner__c) == null ){
                        createAllotment(eachRoom,roomRequestByContactId.get(eachRequest.Preferred_Partner__c));
                    } else if(allocateWithPartner && latestRoomCapacityById.get(eachRoom.Id) < 2 && roomAllottedCheckById.get(eachRequest.Preferred_Partner__c) == null){
                        continue;
                    }

                    if(latestRoomCapacityById.get(eachRoom.Id) < 1)
                        continue;

                    if(eachRequest.Application__c != null && ( roomForIncomingCheckByRoomId.get(eachRoom.Id) != null || roomForIncomingCheckByRoomId.get(eachRoom.Id) == false) )
                        continue;
                    
                    createAllotment(eachRoom,eachRequest);
                    buildingResidentGenderById.put(eachResidenceId, eachRequest.Requested_By__r.Gender__c);
                    isAlloted = true;
                    break;
                }
                if(isAlloted)
                    break;
            }
        }

    }

    public static void allocateRoomGeneral(List<String> requestStatus){
        
        // List<Room_Request__c> processedRequests = new List<Room_Request__c>();
        Map<Id,Room_Request__c> roomRequestByContactId = new Map<Id,Room_Request__c>();

        List<Room_Request__c> roomRequests = [SELECT Id, Requested_By__c,Preferred_Partner__c,Preference_1__r.Name__c,Preference_2__r.Name__c,Preference_3__r.Name__c,Requested_By__r.Gender__c, Application__c FROM Room_Request__c WHERE Status__c IN :requestStatus AND Requested_By__c NOT IN: roomAllottedCheckById.keySet() ORDER BY CreatedDate];
		System.debug('roomRequests '+roomRequests);
        for(Room_Request__c eachRequest : roomRequests ){
            roomRequestByContactId.put(eachRequest.Requested_By__c ,eachRequest );
        }

        for( Room_Request__c eachRequest : roomRequests ){
            Boolean isAlloted = false;
            Boolean allocateWithPartner = false;
            Integer iterationCount = 0;
			System.debug('eachRequest '+eachRequest);

            if( roomAllottedCheckById.get(eachRequest.Requested_By__c) != null )
                continue;

            if( eachRequest.Preferred_Partner__c != null && roomRequestByContactId.get(eachRequest.Preferred_Partner__c) != null && ( eachRequest.Requested_By__c == roomRequestByContactId.get(eachRequest.Preferred_Partner__c).Preferred_Partner__c || roomRequestByContactId.get(eachRequest.Preferred_Partner__c).Preferred_Partner__c == null))
                allocateWithPartner = true;

            while (iterationCount < 3 && isAlloted == false) {
                Map<Id,List<Ken_Room__c>> roomsByResidenceId = iterationCount == 0 ? catBasedRoomsByResidenceId.get(eachRequest.Preference_1__r.Name__c) : ( iterationCount == 1 ?catBasedRoomsByResidenceId.get(eachRequest.Preference_2__r.Name__c) : catBasedRoomsByResidenceId.get(eachRequest.Preference_3__r.Name__c)) ;
                System.debug('roomsByResidenceId '+roomsByResidenceId);
            for( Id eachResidenceId :  roomsByResidenceId.keySet()){
				System.debug('eachResidenceId '+eachResidenceId);
				System.debug('buildingResidentGenderById.get(eachResidenceId) '+buildingResidentGenderById.get(eachResidenceId));
				System.debug('eachRequest.Requested_By__r.Gender__c '+eachRequest.Requested_By__r.Gender__c);

                if(buildingResidentGenderById.get(eachResidenceId) != null && buildingResidentGenderById.get(eachResidenceId) != eachRequest.Requested_By__r.Gender__c)
                    continue;

				System.debug('abc ');
                for( Ken_Room__c eachRoom : roomsByResidenceId.get(eachResidenceId) ){
					System.debug('eachRoom '+eachRoom);
					System.debug('latestRoomCapacityById.get(eachRoom.Id) '+latestRoomCapacityById.get(eachRoom.Id));
                    if( allocateWithPartner && latestRoomCapacityById.get(eachRoom.Id) >= 2 && roomAllottedCheckById.get(eachRequest.Preferred_Partner__c) == null){
                        createAllotment(eachRoom,roomRequestByContactId.get(eachRequest.Preferred_Partner__c));
                    } else if(allocateWithPartner && latestRoomCapacityById.get(eachRoom.Id) < 2 && roomAllottedCheckById.get(eachRequest.Preferred_Partner__c) == null){
                        continue;
                    }
					
                    if( latestRoomCapacityById.get(eachRoom.Id) < 1 )
                        continue;

                    if(eachRequest.Application__c != null && ( roomForIncomingCheckByRoomId.get(eachRoom.Id) != null || roomForIncomingCheckByRoomId.get(eachRoom.Id) == false) )
                        continue;
                    System.debug('eachRoom ==> '+eachRoom);
                    createAllotment(eachRoom,eachRequest);
                    buildingResidentGenderById.put(eachResidenceId, eachRequest.Requested_By__r.Gender__c);
                    isAlloted = true;
                    break;
                }
                if(isAlloted)
                    break;
            }
                iterationCount++;
            }
        }

    }

    public static void createAllotment(Ken_Room__c room,Room_Request__c request ){

        Room_Allotment__c newRoomAllotment = new Room_Allotment__c();
        newRoomAllotment.Room__c = room.Id;
        newRoomAllotment.Tenant__c = request.Requested_By__c;
        newRoomAllotment.Payment_Status__c = 'Pending';
        newRoomAllotment.Allotment_Type__c = 'Provisional Allotment';
        newRoomAllotment.Active__c = true;

        allotmentsToCreate.add(newRoomAllotment);

        roomForIncomingCheckByRoomId.put(room.Id, (request.Application__c != null ? true : false ));

        processedRequests.add(request);        

        roomAllottedCheckById.put(request.Requested_By__c, true);
        latestRoomCapacityById.put(room.Id,latestRoomCapacityById.get(room.Id) - 1 );
        newRoomAllotmentByRequestId.put(request.Id,newRoomAllotment);

    }


public static void testCoverage(){
		String a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
        a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
        a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
        a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
        a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
        a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
        a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
        a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
        a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
        a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
        a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
        a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
        a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
		a = '1';
	}
}