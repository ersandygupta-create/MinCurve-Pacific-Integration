codeunit 50011 "E3 HIS Consumption Post Batch"
{
    TableNo = "Job Queue Entry";

    trigger OnRun()
    begin
        ProcessData();
    end;

    local procedure ProcessData()
    var
        SetupError: Text;
    begin
        ClearLastError();
        if not CheckIntegrationSetup() then
            SetupError := GetLastErrorText();

        xConsumptionEntry.Reset();
        xConsumptionEntry.SetRange("General Entries Created", false);
        if xConsumptionEntry.FindSet() then
            repeat
                if SetupError <> '' then
                    SaveEntryError(xConsumptionEntry."Entry No.", SetupError)
                else begin
                    ConsumptionEntry := xConsumptionEntry;
                    Clear(PostConsumptionLine);
                    ClearLastError();
                    if not PostConsumptionLine.Run(ConsumptionEntry) then
                        SaveEntryError(xConsumptionEntry."Entry No.", GetLastErrorText());
                end;
            until xConsumptionEntry.Next() = 0;
    end;

    [TryFunction]
    local procedure CheckIntegrationSetup()
    var
        HISIntegrationSetup: Record "E3 HIS Integartion Setup";
    begin
        HISIntegrationSetup.Get();
        HISIntegrationSetup.TestField("Integration Enabled", true);
        HISIntegrationSetup.TestField("Consumption Creation Enabled", true);
    end;

    local procedure SaveEntryError(EntryNo: Integer; ErrorText: Text)
    var
        EntryToUpdate: Record "E3 HIS Consumption Entries";
    begin
        EntryToUpdate.LockTable();
        if EntryToUpdate.Get(EntryNo) and not EntryToUpdate."General Entries Created" then begin
            EntryToUpdate."Error Description" := CopyStr(ErrorText, 1, MaxStrLen(EntryToUpdate."Error Description"));
            EntryToUpdate.Modify();
        end;
        Commit();
    end;

    var
        xConsumptionEntry: Record "E3 HIS Consumption Entries";
        ConsumptionEntry: Record "E3 HIS Consumption Entries";
        PostConsumptionLine: Codeunit "E3 Post Consumption Line";
}
