function GetFSETypeInternal(st: pstat): EFSEntityKind; inline;
begin
    case (st^.st_mode and S_IFMT) of
        S_IFBLK: Result := EFSEntityKind.Block;
        S_IFCHR: Result := EFSEntityKind.CharDev;
        S_IFDIR: Result := EFSEntityKind.Folder;
        S_IFIFO: Result := EFSEntityKind.Pipe;
        S_IFLNK: Result := EFSEntityKind.Symlink;
        S_IFREG: Result := EFSEntityKind.NormalFile;
        S_IFSOCK: Result := EFSEntityKind.Socket;
    end;
end;

procedure TFSProperties.PopulateFSInfo;
{$push}
    {$warn 5057 off}
var st: stat;
begin
    if FpLStat(path, st) <> 0 then
    begin
        kd := EFSEntityKind.StatFailure;
        Exit;
    end;

    kd := GetFSETypeInternal(@st);
    if kd = EFSEntityKind.Symlink then
        symlinktarget := string(RealPath(PChar(path), Nil));

    if (st.st_mode and S_IXUSR) <> 0 then
        Perms[0] := Perms[0] or EXECUTE;
    if (st.st_mode and S_IRUSR) <> 0 then
        Perms[0] := Perms[0] or SEEK;
    if (st.st_mode and S_IWUSR) <> 0 then
        Perms[0] := Perms[0] or MODIFY;

    if (st.st_mode and S_IXGRP) <> 0 then
        Perms[1] := Perms[1] or EXECUTE;
    if (st.st_mode and S_IRGRP) <> 0 then
        Perms[1] := Perms[1] or SEEK;
    if (st.st_mode and S_IWGRP) <> 0 then
        Perms[1] := Perms[1] or MODIFY;

    if (st.st_mode and S_IXOTH) <> 0 then
        Perms[2] := Perms[2] or EXECUTE;
    if (st.st_mode and S_IROTH) <> 0 then
        Perms[2] := Perms[2] or SEEK;
    if (st.st_mode and S_IWOTH) <> 0 then
        Perms[2] := Perms[2] or MODIFY;

    // SetUserID_OnExec := (st.st_mode and S_ISUID) <> 0;
    // SetGroupID_OnExec := (st.st_mode and S_ISGID) <> 0;
    // Sticky := (st.st_mode and S_ISVTX) <> 0;

    if Kind <> FOLDER then
        sz := st.st_size
    else
        sz := 0;
    lat := UnixToDateTime(st.st_atime);
    lmt := UnixToDateTime(st.st_mtime);
    // HardLinkCount := st.st_nlink;
    Gid := st.st_gid;
    Uid := st.st_uid;
end;
{$pop}

function TFSProperties.IsHidden: bool;
begin
    return(Name.StartsWith('.') and (Name[2] <> '/') and (Name[2] <> '\'));
end;

procedure TFSProperties.SetPermission(const scope: EPermissionScope; const flag: byte);
begin
    TODO;
end;

constructor TDirEnumerator.Create(path: string);
begin
    target := path;
    dir := fpOpenDir(target);
    Assert(dir <> nil, Format('opendir() failed: %s', [ GetLastStrErrno ]));
end;

destructor TDirEnumerator.Destroy;
begin
    if dir <> nil then
        fpCloseDir(dir^);
end;

function TDirEnumerator.GetCurrent: string;
begin
    if entry = nil then return('');
    return(entry^.d_name);
end;

function TDirEnumerator.MoveNext: bool;
begin
    entry := fpReadDir(dir^);
    return(entry <> nil);
end;

procedure TDirEnumerator.Reset;
begin
    fpCloseDir(dir^);
    dir := fpOpenDir(target);
end;

function GetFSEntityType(const p: string): EFSEntityKind;
{$push}
    {$warn 5057 off}
var st: stat;
begin
    if FpLStat(p, st) <> 0 then
        return(EFSEntityKind.StatFailure);
    return(GetFSETypeInternal(@st));
end;
{$pop}
