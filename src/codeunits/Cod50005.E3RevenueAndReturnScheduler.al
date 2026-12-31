codeunit 50005 "E3 Rev./Rev. Ret. Scheduler"
{
    TableNo = "Job Queue Entry";

    trigger OnRun()
    begin
        ProcessData();
    end;

    local procedure ProcessData()
    begin
        xRevHeader.Reset();
        xRevHeader.SetRange("Create Revenue", false);
        if xRevHeader.FindSet() then
            repeat
                RevHeader := xRevHeader;
                Clear(RevPostMgmt);
                RevPostMgmt.UseSchedulerSetup();
                ClearLastError();
                if not RevPostMgmt.Run(RevHeader) then
                    SaveHeaderError(xRevHeader, GetLastErrorText());
            until xRevHeader.Next() = 0;
    end;

    local procedure SaveHeaderError(SourceHeader: Record "E3 HIS Revenue Header"; ErrorText: Text)
    var
        HeaderToUpdate: Record "E3 HIS Revenue Header";
    begin
        if HeaderToUpdate.Get(SourceHeader."Entry No.", SourceHeader."Record Type",
            SourceHeader."Document Type", SourceHeader."Document No.")
        then begin
            HeaderToUpdate."Error Description" := CopyStr(ErrorText, 1, MaxStrLen(HeaderToUpdate."Error Description"));
            HeaderToUpdate.Modify();
            Commit();
        end;
    end;

    var
        xRevHeader: Record "E3 HIS Revenue Header";
        RevHeader: Record "E3 HIS Revenue Header";
        RevPostMgmt: Codeunit "E3 Revenue Post Mgmt.";
}
