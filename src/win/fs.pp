function GetFSETypeInternal(const dwAttrs: DWORD): EFSEntityKind; inline;
begin
    case dwAttrs of
        INVALID_FILE_ATTRIBUTES: // From GetFileAttributes
            return(STATFAILURE);
        FILE_TYPE_UNKNOWN: // From GetFileType
            if GetLastError <> NO_ERROR then
                return(STATFAILURE)
            else
                return(UNKNOWN);
        FILE_TYPE_CHAR: // From GetFileType
            return(CHARDEV);
        FILE_TYPE_PIPE: // From GetFileType
            return(PIPE);
        otherwise
            if (dwAttrs and FILE_ATTRIBUTE_REPARSE_POINT) <> 0 then
                return(SYMLINK)
            else if (dwAttrs and FILE_ATTRIBUTE_DIRECTORY) <> 0 then
                return(FOLDER)
            else if (dwAttrs and FILE_ATTRIBUTE_NORMAL) <> 0 then
                return(NORMALFILE);
    end;
end;

function FileTimeToDateTime(const t: FILETIME): TDateTime;
{$push}{$warn 5057 off}
var utc: TSYSTEMTIME;
begin
    Result := 0;
    if not FileTimeToSystemTime(t, utc) then Exit;
    Result := SystemTimeToDateTime(utc);
end;
{$pop}

{$region TFSProperties}
procedure TFSProperties.PopulateFSInfo;
{$push}
    {$warn 5057 off}
var
    hdlr: HANDLE;
    fAttr: BY_HANDLE_FILE_INFORMATION;
    fullSz: LARGE_INTEGER;
begin
    // The second arg: It can be 0 - in that case CreateFile will only query metadatas
    // The third arg allows you to whether allow other processes to open,read,write,rename
    // and delete the current file we're using. 0 disallows that, and we don't want PopulateFSInfo
    // to be interrupted.
    hdlr := CreateFile(pchar(Path), GENERIC_READ, 0, nil, OPEN_EXISTING,
                       FILE_ATTRIBUTE_NORMAL or FILE_ATTRIBUTE_DIRECTORY or FILE_ATTRIBUTE_HIDDEN, 0);
    if (hdlr = INVALID_HANDLE_VALUE) or (not GetFileInformationByHandle(hdlr, @fAttr)) then
    begin
        kd := EFSEntityKind.StatFailure;
        Exit;
    end;

    kd := GetFSETypeInternal(fAttr.dwFileAttributes);
    // TODO: Maybe use GetFileType?

    if kd = FOLDER then
        sz := 0;
    else begin
        fullSz.HighPart := fAttr.nFileSizeHigh;
        fullSz.LowPart := fAttr.nFileSizeLow;
        sz := fullSz.QuadPart;
    end;
    lat := FileTimeToDateTime(fAttr.ftLastAccessTime);
    lmt := FileTimeToDateTime(fAttr.ftLastWriteTime);
end;
{$pop}

function TFSProperties.Attributes: DWORD;
begin
    return(dwAttrs);
end;

function TFSProperties.IsHidden: bool;
begin
    return((dwAttrs and FILE_ATTRIBUTE_HIDDEN) <> 0);
end;

procedure TFSProperties.SetPermission(const scope: EPermissionScope; const flag: byte);
{$push}{$warn 5024 off}
begin
    TODO;
end;
{$pop}
{$endregion}

{$region TDirEnumerator}
constructor TDirEnumerator.Create(path: string);
begin
    target := path;
    hFind := windows.FindFirstFile(pchar(target + '\*'), @dFind);
    Assert(hFind <> INVALID_HANDLE_VALUE, Format('FindFirstFile() failed: %u', [ GetLastError() ]));
end;

destructor TDirEnumerator.Destroy;
begin
    if hFind <> INVALID_HANDLE_VALUE then
        windows.FindClose(hFind);
end;

function TDirEnumerator.GetCurrent: string;
begin
    return(dFind.cFileName);
end;

function TDirEnumerator.MoveNext: bool;
begin
    return(windows.FindNextFile(hFind, @dFind));
end;

procedure TDirEnumerator.Reset;
begin
    if hFind <> INVALID_HANDLE_VALUE then
        windows.FindClose(hFind);
    hFind := FindFirstFile(pchar(target + '\*'), @dFind);
    Assert(hFind <> INVALID_HANDLE_VALUE, Format('FindFirstFile() failed: %u', [ GetLastError() ]));
end;
{$endregion}

function GetFSEntityType(const p: string): EFSEntityKind;
begin
    Assert(not p.IsEmpty);
    return(GetFSETypeInternal(GetFileAttributes(pchar(p))));
end;
