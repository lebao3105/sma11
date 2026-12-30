unit small.fs;

interface
{$I fs.inc}

implementation

uses
    sysutils,
    strutils,
    dateutils,
    small.base,
    small.arr
    ;

{$if defined(UNIX)}
    {$I unix/fs.pp}
{$elseif defined(WINDOWS)}
    {$I win/fs.pp}
{$else}
    {$fatal Unsupported OS!}
{$endif}

{$region TPathEnumerator}
constructor TPathEnumerator.Create(const path: string);
begin
    Update(path);
end;

class operator TPathEnumerator.in(const component: string; const s: TPathEnumerator): bool;
begin
    return(component in s.splits);
end;

procedure TPathEnumerator.Update(const path: string);
begin
    splits := SplitString(path, '/\');
    if splits[0] = '' then
        splits[0] := DirectorySeparator;
    idx := -1;
end;

function TPathEnumerator.GetComponent(const i: sizeint): string;
begin
    return(splits[i]);
end;

function TPathEnumerator.GetCurrent: string;
begin
    return(splits[idx]);
end;

function TPathEnumerator.MoveNext: bool;
begin
    Result := (idx + 1) <= High(splits);
    if Result then idx += 1;
end;

function TPathEnumerator.GetSz: sizeint;
begin
    return(length(splits));
end;

procedure TPathEnumerator.Reset;
begin
    idx := -1;
end;
{$endregion}

{$region TFSProperties}
constructor TFSProperties.Create(const p: string; const populateData: bool);
begin
    SetPath(p, populateData);
end;

destructor TFSProperties.Destroy;
begin
    if Assigned(dirIterator.GetEnumerator) then
        dirIterator.GetEnumerator.Destroy;
    inherited Destroy;
end;

function TFSProperties.GetPath: string;
begin
    Result := target;
end;

procedure TFSProperties.SetPath(const p: string; const repopulate: bool);
var temp: string;
begin
    temp := trim(p);
    Assert(Length(temp) > 0, 'Empty path given to TFSProperties.SetPath');
    target := temp;
    pathIterator.Update(temp);

    if repopulate then begin
        PopulateFSInfo;
        if Kind = FOLDER then
            dirIterator.Recreate(temp);
    end;
end;

function TFSProperties.GetName: string;
begin
    return(pathIterator[pathIterator.NumberOfComponents - 1]);
end;

function TFSProperties.GetRoot: string;
begin
    if IsAbsolute then return(pathIterator[0])
    else return('');
end;

function TFSProperties.GetParentPath: string;
begin
    return(target.Remove(target.Length - GetName.Length));
end;

function TFSProperties.GetFileExt: string;
var splits: specialize TArray<string>;
begin
    if not ContainsText('.', GetName) then return('');
    splits := SplitString(GetName, '.');
    return(specialize ArrayGetFromEnd<string>(splits, 0));
end;

function TFSProperties.IsAbsolute(const strict: bool): bool;
begin
    // TODO: Fix this sickass algo
    if strict then return(ContainsText('./', Path) or ContainsText('.\', Path))
    else return(StartsText('./', Path) or StartsText('.\', Path) or StartsText('..', Path));
end;

function TFSProperties.HasPermission(const scope: EPermissionScope; const flag: byte): bool;
begin
    return((perms[uint8(scope)] and flag) <> 0);
end;

function TFSProperties.Size: qword;
begin
    return(sz);
end;

function TFSProperties.LastAccessTime: TDateTime;
begin
    return(lat);
end;

function TFSProperties.LastModifyTime: TDateTime;
begin
    return(lmt);
end;

function TFSProperties.Kind: EFSEntityKind;
begin
    return(kd);
end;

function TFSProperties.SymlinkPointsTo: string;
begin
    return(symlinktarget);
end;

function TFSProperties.GroupID: cardinal;
begin
    return(gid);
end;

function TFSProperties.UserID: cardinal;
begin
    return(uid);
end;

function TFSProperties.GetEnumerator: TPathEnumerator;
begin
    return(pathIterator);
end;

function TFSProperties.GetDirEnumerator: IteratorWrapper;
begin
    return(dirIterator);
end;

procedure TFSProperties.IteratorWrapper.Recreate(const target: string);
begin
    it := TDirEnumerator.Create(target);
end;

function TFSProperties.IteratorWrapper.GetEnumerator: TDirEnumerator;
begin
    return(it);
end;
{$endregion}

{ Global functions }

function IOResultToString: string;
begin
    case IOResult of
        0:   Result := '';

        // DOS Errors
        2:   Result := ERR_FILE_NOT_FOUND;
        3:   Result := ERR_PATH_NOT_FOUND;
        4:   Result := ERR_TOO_MANY_OPEN_FILES;
        5:   Result := ERR_ACCESS_DENIED;
        6:   Result := ERR_INVALID_FILE_HANDLE;
        12:  Result := ERR_INVALID_FILE_ACCESS;
        15:  Result := ERR_INVALID_DISK_NUMBER;
        16:  Result := ERR_CANNOT_REMOVE_DIR;
        17:  Result := ERR_CANNOT_RENAME_VOLUMES;

        // I/O Errors
        100: Result := ERR_DISK_READ;
        101: Result := ERR_DISK_WRITE;
        102: Result := ERR_FILE_NOT_ASSIGNED;
        103: Result := ERR_FILE_NOT_OPEN;
        104: Result := ERR_FILE_NOT_OPEN_INPUT;
        105: Result := ERR_FILE_NOT_OPEN_OUTPUT;
        106: Result := ERR_INVALID_NUMBER;

        // Fatal Errors
        150: Result := ERR_WRITE_PROTECTED;
        151: Result := ERR_UNKNOWN_DEVICE;
        152: Result := ERR_DRIVE_NOT_READY;
        153: Result := ERR_UNKNOWN_COMMAND;
        154: Result := ERR_CRC_CHECK_FAILED;
        155: Result := ERR_INVALID_DRIVE;
        156: Result := ERR_SEEK_ERROR;
        157: Result := ERR_INVALID_MEDIA_TYPE;
        158: Result := ERR_SECTOR_NOT_FOUND;
        159: Result := ERR_PRINTER_OUT_OF_PAPER;
        160: Result := ERR_DEVICE_WRITE;
        161: Result := ERR_DEVICE_READ;
        162: Result := ERR_HARDWARE_FAILURE;
    else
        Result := Format(ERR_UNKNOWN_IO_RESULT, [IOResult]);
    end;
end;

end.
