report 50050 "E3 Purchase Indent Excel"
{
    ApplicationArea = All;
    Caption = 'Purchase Indent Excel Report';
    ProcessingOnly = true;
    UsageCategory = ReportsAndAnalysis;

    dataset
    {
        dataitem(Header; "E3 Purchase Indent Header")
        {
            RequestFilterFields = "Document No.", "Request Date", "Shortcut Dimension 1 Code", Status;

            dataitem(IndentLine; "E3 Purchase Indent Line")
            {
                DataItemLink = "Document No." = field("Document No.");

                trigger OnAfterGetRecord()
                var
                    OrderLine: Record "Purchase Line";
                begin
                    OrderLine.SetRange("Document Type", OrderLine."Document Type"::Order);
                    OrderLine.SetRange("Indent No.", IndentLine."Document No.");
                    OrderLine.SetRange("Indent Line No.", IndentLine."Line No.");
                    if OrderLine.FindSet() then
                        repeat
                            WriteLine(OrderLine, true);
                        until OrderLine.Next() = 0
                    else
                        WriteLine(OrderLine, false);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Header.CalcFields(Amount);
            end;
        }
    }

    local procedure WriteReportDetails()
    begin
        ExcelBuffer.SetUseInfoSheet();
        WriteDetailRow('Company', CompanyName());
        WriteDetailRow('Report Name', ReportNameLbl);
        WriteDetailRow('Request Date Filter', Header.GetFilter("Request Date"));
        WriteDetailRow('Unit Code Filter', Header.GetFilter("Shortcut Dimension 1 Code"));
        WriteDetailRow('Indent No. Filter', Header.GetFilter("Document No."));
        WriteDetailRow('Status Filter', Header.GetFilter(Status));
        ExcelBuffer.NewRow();
        AddText('Report Generation Date: ' + Format(Today()));
        ExcelBuffer.NewRow();
    end;

    local procedure WriteDetailRow(DetailCaption: Text; DetailValue: Text)
    begin
        ExcelBuffer.NewRow();
        ExcelBuffer.AddColumn(DetailCaption + ': ' + DetailValue, false, '', true, false, false, '', ExcelBuffer."Cell Type"::Text);
    end;

    trigger OnPreReport()
    begin
        WriteReportDetails();
        ExcelBuffer.NewRow();
        ExcelBuffer.AddColumn('MONTH', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('BU', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Business Unit name', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Request Date', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Indent No', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Indentor Name', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Indenter Dept', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Requested By', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('requested by dept', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('requested by dept Code', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Expected Receive date', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('CREATED DATE', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('ITEM NO.', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('TYPE OF SERVICE', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Indent amount', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('requested Qty', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Uom', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Unit Cost', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Net Amount', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Line item Remarks', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('approved Qty', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('apporved amount', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('qoutation qty', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('qoutation amount', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('APPROVAL DATE', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('APPROVAL BY', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('ORDER DATE', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('ORDER NUMBER', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('VENDOR NAME', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('PO Approval Status', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('LINE ITEMS', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('QUANTITY', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('AMOUNT', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Item type', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Requested Receive date', false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);
    end;

    trigger OnPostReport()
    begin
        ExcelBuffer.CreateNewBook(ReportNameLbl);
        ExcelBuffer.WriteSheet(ReportNameLbl, CompanyName(), UserId());
        ExcelBuffer.CloseBook();
        ExcelBuffer.SetFriendlyFilename(ReportNameLbl);
        ExcelBuffer.OpenExcel();
    end;

    var
        ExcelBuffer: Record "Excel Buffer" temporary;
        ReportNameLbl: Label 'Purchase Indent Report';

    local procedure WriteLine(OrderLine: Record "Purchase Line"; HasOrderLine: Boolean)
    var
        OrderHeader: Record "Purchase Header";
        MonthText: Text;
        VendorName: Text;
        ApprovalStatus: Text;
        OrderNo: Code[20];
    begin
        if Header."Request Date" <> 0D then
            MonthText := UpperCase(Format(Header."Request Date", 0, '<Month Text,3>-<Year>'))
        else
            if Header.SystemCreatedAt <> 0DT then
                MonthText := UpperCase(Format(DT2Date(Header.SystemCreatedAt), 0, '<Month Text,3>-<Year>'));

        OrderNo := IndentLine."Purchase Order No.";
        VendorName := IndentLine."Vendor Name";
        if HasOrderLine then
            OrderNo := OrderLine."Document No.";
        if OrderNo <> '' then
            if OrderHeader.Get(OrderHeader."Document Type"::Order, OrderNo) then begin
                VendorName := OrderHeader."Buy-from Vendor Name";
                ApprovalStatus := Format(OrderHeader.Status);
            end;

        ExcelBuffer.NewRow();
        AddText(MonthText);
        AddText(Header."Shortcut Dimension 1 Code");
        AddText(Header."Business Unit Name");
        AddDate(Header."Request Date");
        AddText(Header."Document No.");
        AddText(Header."Indenter Name");
        AddText(Header."Department Name");
        AddText(Header."Requested To");
        AddText(Header."To Department Name");
        AddText(Header."To Department Code");
        AddDate(Header."Expected Receive Date");
        AddDate(DT2Date(Header.SystemCreatedAt));
        AddText(IndentLine."No.");
        AddText(IndentLine.Description);
        AddNumber(Header.Amount);
        AddNumber(IndentLine."Requested Qty");
        AddText(IndentLine."Unit of Measure");
        AddNumber(IndentLine."Unit Cost");
        AddNumber(IndentLine.Amount);
        AddText(IndentLine.Remarks);
        AddNumber(IndentLine."Approved Qty");
        AddNumber(IndentLine."Approved Qty" * IndentLine."Unit Cost");
        AddNumber(IndentLine."Ordered Qty");
        AddNumber(IndentLine."Quotation Amount");
        AddDate(DT2Date(Header."Approval Date Time"));
        AddText(Header."Approved By");
        AddDate(OrderHeader."Order Date");
        AddText(OrderNo);
        AddText(VendorName);
        AddText(ApprovalStatus);
        if HasOrderLine then begin
            AddNumber(OrderLine."Line No.");
            AddNumber(OrderLine.Quantity);
            AddNumber(OrderLine."Line Amount");
        end else begin
            AddText('');
            AddText('');
            AddText('');
        end;
        AddText(Format(IndentLine.Type));
        AddDate(IndentLine."Requested Received Date");
    end;

    local procedure AddText(Value: Text)
    begin
        ExcelBuffer.AddColumn(Value, false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
    end;

    local procedure AddNumber(Value: Decimal)
    begin
        ExcelBuffer.AddColumn(Value, false, '', false, false, false, '', ExcelBuffer."Cell Type"::Number);
    end;

    local procedure AddDate(Value: Date)
    begin
        if Value = 0D then
            AddText('')
        else
            ExcelBuffer.AddColumn(Value, false, '', false, false, false, 'dd-mm-yyyy', ExcelBuffer."Cell Type"::Date);
    end;
}
