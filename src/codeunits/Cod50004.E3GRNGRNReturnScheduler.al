codeunit 50004 "E3 GRN/GRN Return Scheduler"
{
    TableNo = "Job Queue Entry";

    trigger OnRun()
    begin
        ProcessData();
    end;

    local procedure ProcessData()
    begin
        xGRNHeader.Reset();
        xGRNHeader.SetRange("Create PO", false);
        if xGRNHeader.FindSet() then
            repeat
                GRNHeader := xGRNHeader;
                Clear(ProcessGRNReturn);
                ProcessGRNReturn.EnableDocumentErrorHandling();
                ClearLastError();
                if not ProcessGRNReturn.Run(GRNHeader) then
                    SaveHeaderError(xGRNHeader, GetLastErrorText());
            until xGRNHeader.Next() = 0;
    end;

    local procedure SaveHeaderError(SourceHeader: Record "E3 HIS Purchase Header"; ErrorText: Text)
    var
        HeaderToUpdate: Record "E3 HIS Purchase Header";
    begin
        if HeaderToUpdate.Get(SourceHeader."Entry No.", SourceHeader."Record Type",
            SourceHeader."Document Type", SourceHeader."Document No.")
        then
            if not HeaderToUpdate."Create PO" then begin
                HeaderToUpdate."Error Description" := CopyStr(ErrorText, 1, MaxStrLen(HeaderToUpdate."Error Description"));
                HeaderToUpdate.Modify();
                Commit();
            end;
    end;

    var
        xGRNHeader: Record "E3 HIS Purchase Header";
        GRNHeader: Record "E3 HIS Purchase Header";
        ProcessGRNReturn: Codeunit "E3 GRN/Return Scheduler";
}
