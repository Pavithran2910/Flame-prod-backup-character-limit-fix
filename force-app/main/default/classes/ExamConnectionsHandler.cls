/**
 * @description       : Handles Exam_Connections__c trigger logic
 * @author            : Your.Name@org.com
 * @last modified on  : 04-04-2025
 * @last modified by  : Your.Name@org.com
 **/
public class ExamConnectionsHandler extends TriggerHandler {
    
    // === BEFORE UPDATE ===
    public override void processBeforeUpdate() {
     
        updateComponentScore((List<Exam_Connections__c>) Trigger.new);
    }

    // === AFTER UPDATE ===
    public override void processAfterUpdate() {
        updateSeatingPlanStatus((List<Exam_Connections__c>) Trigger.new);
        checkSeatAvailability((List<Exam_Connections__c>) Trigger.new);
    }

    // === NEW METHOD: Update Seating Plan Status on Parent Exam__c ===
    private static void updateSeatingPlanStatus(List<Exam_Connections__c> updatedConnections) {
        Set<Id> examIds = new Set<Id>();
        
        // Collect Exam__c IDs from updated Exam_Connections__c records
        for (Exam_Connections__c conn : updatedConnections) {
            if (conn.Exam_Name__c != null) {
                examIds.add(conn.Exam_Name__c);
            }
        }

        if (examIds.isEmpty()) return;

        // Query all related Exam_Connections__c records
        List<Exam_Connections__c> allConnections = [
            SELECT Id, Exam_Name__c, Eligibility__c, Seat_Number__c
            FROM Exam_Connections__c
            WHERE Exam_Name__c IN :examIds AND Eligibility__c = 'Eligible'
        ];

        // Group by Exam__c ID
        Map<Id, List<Exam_Connections__c>> connectionsByExam = new Map<Id, List<Exam_Connections__c>>();
        for (Exam_Connections__c conn : allConnections) {
            Id examId = conn.Exam_Name__c;
            if (!connectionsByExam.containsKey(examId)) {
                connectionsByExam.put(examId, new List<Exam_Connections__c>());
            }
            connectionsByExam.get(examId).add(conn);
        }

        // Prepare exams to update
        List<Exam__c> examsToUpdate = new List<Exam__c>();

        for (Id examId : connectionsByExam.keySet()) {
            List<Exam_Connections__c> relatedConnections = connectionsByExam.get(examId);
            Boolean hasEligibleWithNoSeat = false;
            Boolean allHaveNoSeat = true;

            for (Exam_Connections__c conn : relatedConnections) {
                // Check if any eligible student has no seat
                if (conn.Eligibility__c == 'Eligible' && 
                    (conn.Seat_Number__c == null || String.valueOf(conn.Seat_Number__c).trim() == '')) {
                    hasEligibleWithNoSeat = true;
                }
                
                // If any record has a seat number, not all are blank
                if (conn.Seat_Number__c != null && String.valueOf(conn.Seat_Number__c).trim() != '') {
                    allHaveNoSeat = false;
                }
            }

            String newStatus;
            if (hasEligibleWithNoSeat) {
                newStatus = 'In Progress';
            } else if (allHaveNoSeat) {
                newStatus = 'Pending';
            } else {
                 newStatus = 'Completed';
            }

            examsToUpdate.add(new Exam__c(
                Id = examId,
                Seating_Plan_Status__c = newStatus
            ));
        }

        // Perform update
        if (!examsToUpdate.isEmpty()) {
            try {
                update examsToUpdate;
            } catch (DmlException e) {
                System.debug('Error updating Exam__c records: ' + e.getMessage());
                // Optionally, add errors to trigger records if needed
            }
        }
    }

    // === EXISTING METHODS BELOW ===
    
    private static void checkSeatAvailability(List<Exam_Connections__c> examConnections) {
        Set<Id> examConnectionIds = new Set<Id>();
        Set<Id> facilityIds = new Set<Id>();
        Map<Id, List<Exam_Connections__c>> examConnectionByFacilityId = new Map<Id, List<Exam_Connections__c>>();
        
        for (Exam_Connections__c eachExamConnection : examConnections) {
            Exam_Connections__c oldConn = (Exam_Connections__c) Trigger.oldMap.get(eachExamConnection.Id);
            
            if (oldConn.Seat_Number__c != null && eachExamConnection.Seat_Number__c == null) {
      		  continue;
    		}
            
            if (eachExamConnection.Seat_Number__c == oldConn.Seat_Number__c) continue;
            examConnectionIds.add(eachExamConnection.Id);
        }

        Map<Id, Exam_Connections__c> examConnectionById = new Map<Id, Exam_Connections__c>(
            [
                SELECT Id, Seat_Number__c, Facility_Booking__r.FacilityID__r.hed__Capacity__c,
                       Facility_Booking__r.FacilityID__c, Facility_Booking__c,
                       Facility_Booking__r.Start_Date_and_Time__c, Facility_Booking__r.End_Date_and_Time__c
                FROM Exam_Connections__c
                WHERE Id IN :examConnectionIds
            ]
        );

        for (Exam_Connections__c ec : examConnectionById.values()) {
            if (ec.Seat_Number__c > ec.Facility_Booking__r.FacilityID__r.hed__Capacity__c) {
                ((Exam_Connections__c) Trigger.newMap.get(ec.Id)).addError('Seat number exceeds facility capacity.');
            }
            if (ec.Facility_Booking__r.FacilityID__c != null) {
                facilityIds.add(ec.Facility_Booking__r.FacilityID__c);
            }
        }

        for (Exam_Connections__c other : [
            SELECT Id, Seat_Number__c, Student_Name__r.Name, Facility_Booking__r.FacilityID__c,
                   Facility_Booking__r.Start_Date_and_Time__c, Facility_Booking__r.End_Date_and_Time__c
            FROM Exam_Connections__c
            WHERE Facility_Booking__r.FacilityID__c IN :facilityIds
              AND Id NOT IN :examConnectionIds
              AND Seat_Number__c != NULL
              AND Facility_Booking__c != NULL
              AND Facility_Booking__r.Start_Date_and_Time__c >= Today
        ]) {
            Id fid = other.Facility_Booking__r.FacilityID__c;
            if (!examConnectionByFacilityId.containsKey(fid)) {
                examConnectionByFacilityId.put(fid, new List<Exam_Connections__c>());
            }
            examConnectionByFacilityId.get(fid).add(other);
        }

        for (Exam_Connections__c ec : examConnectionById.values()) {
            
             if (ec.Seat_Number__c == null) continue;
            
            List<Exam_Connections__c> related = examConnectionByFacilityId.get(ec.Facility_Booking__r.FacilityID__c);
            if (related == null) continue;

            for (Exam_Connections__c other : related) {
                
                if (other.Facility_Booking__r.Start_Date_and_Time__c == null || other.Facility_Booking__r.End_Date_and_Time__c == null) {
                    continue;
                	}
                if (ec.Seat_Number__c != other.Seat_Number__c ||
                    ec.Facility_Booking__r.Start_Date_and_Time__c >= other.Facility_Booking__r.End_Date_and_Time__c ||
                    ec.Facility_Booking__r.End_Date_and_Time__c <= other.Facility_Booking__r.Start_Date_and_Time__c) {
                    continue;
                }
                ((Exam_Connections__c) Trigger.newMap.get(ec.Id)).addError(
                    'Seat is already booked by <a href="/' + other.Id + '">' + other.Student_Name__r.Name + '</a>'
                );
            }
        }
    }

    private static void updateComponentScore(List<Exam_Connections__c> examConnections) {
        Map<Id, Decimal> marksMap = new Map<Id, Decimal>();
        Map<Id, Decimal> reMarksMap = new Map<Id, Decimal>();

        for (Exam_Connections__c conn : examConnections) {
            Exam_Connections__c oldConn = (Exam_Connections__c) Trigger.oldMap.get(conn.Id);
            if (conn.Evaluation_Mark__c != oldConn.Evaluation_Mark__c) {
                marksMap.put(conn.Id, conn.Evaluation_Mark__c);
            }
            if (conn.ReEvaluation_Mark__c != oldConn.ReEvaluation_Mark__c) {
                reMarksMap.put(conn.Id, conn.ReEvaluation_Mark__c);
            }
        }

        if (marksMap.isEmpty() && reMarksMap.isEmpty()) return;

        RecordType compRecordType = [
            SELECT Id FROM RecordType 
            WHERE SobjectType = 'Component_Scores__c' AND DeveloperName = 'Component' 
            LIMIT 1
        ];

        Map<Id, Id> examToComponentMap = new Map<Id, Id>();
        for (Exam_Connections__c conn : examConnections) {
            examToComponentMap.put(conn.Id, conn.Component_Scores__c);
        }

                Map<Id, String> componentByExamId = new Map<Id, String>();
        for (Exam_Connections__c conn : [
            SELECT Exam_Name__r.Course_Evaluation_Component__c
            FROM Exam_Connections__c
            WHERE Id IN :marksMap.keySet() OR Id IN :reMarksMap.keySet()
        ]) {
            componentByExamId.put(conn.Id, conn.Exam_Name__r.Course_Evaluation_Component__c);
        }
        List<Component_Scores__c> scoresToUpsert = new List<Component_Scores__c>();

        for (Id connId : marksMap.keySet()) {
            Component_Scores__c cs = new Component_Scores__c();
            cs.Id = examToComponentMap.get(connId);
            cs.Marks_Obtained__c = marksMap.get(connId);
            cs.Course_Connection__c = ((Exam_Connections__c) Trigger.newMap.get(connId)).Course_Connection_ID__c;
            cs.Component_Name__c = componentByExamId.get(connId);
            cs.RecordTypeId = compRecordType.Id;
            scoresToUpsert.add(cs);
        }

        for (Id connId : reMarksMap.keySet()) {
            Component_Scores__c cs = new Component_Scores__c();
            cs.Id = examToComponentMap.get(connId);
            cs.Revaluated_Score__c = reMarksMap.get(connId);
            cs.Course_Connection__c = ((Exam_Connections__c) Trigger.newMap.get(connId)).Course_Connection_ID__c;
            cs.Component_Name__c = componentByExamId.get(connId);
            cs.RecordTypeId = compRecordType.Id;
            scoresToUpsert.add(cs);
        }

        upsert scoresToUpsert;

        // Update lookup on Exam_Connections__c if new score was created
        for (Component_Scores__c cs : scoresToUpsert) {
            for (Exam_Connections__c conn : examConnections) {
                if (conn.Component_Scores__c == null && cs.Course_Connection__c == conn.Course_Connection_ID__c) {
                    conn.Component_Scores__c = cs.Id;
                }
            }
        }
    }
}