@rem adduser([options] user [group] | --group group): N in env:ERRORLEVEL
@rem   addUserWithProfileLikeDebian(options, names)
:adduser
@set ".argp.code=1"
@for %%V in (home shell nohome ingroup nopass nologin gecos group quiet badname want bad) do @set ".au.%%V="
@goto .argp.parse

@rem arg: options with a value
:arg[--home]
@set ".au.want=home"&@goto au.take
:arg[--shell]
@set ".au.want=shell"&@goto au.take
:arg[--ingroup]
@set ".au.want=ingroup"&@goto au.take
:arg[--gecos]
@set ".au.want=gecos"&@goto au.take
:arg[--uid][--gid][--firstuid][--lastuid]
@set ".argp.err=option '%.argp.o%' is not supported: Windows assigns SIDs itself"&@goto .argp.fail
  :au.take
@set ".argp.ret=au.took"&@goto .argp.take
  :au.took
  @if defined .argp.end (@goto .argp.need)
@set ".au.%.au.want%.set=1"&@set ".au.%.au.want%="
  @if defined .argp.w (@set ".au.t=%.argp.w:{q}=%")
  @if defined .argp.w (@set ".au.%.au.want%=%.au.t%")
@goto .argp.next

@rem arg: flags
:arg[--no-create-home]
@set ".au.nohome=1"&@goto .argp.next
:arg[--disabled-password]
@set ".au.nopass=1"&@goto .argp.next
:arg[--disabled-login]
@set ".au.nopass=1"&@set ".au.nologin=1"&@goto .argp.next
:arg[--group]
@set ".au.group=1"&@goto .argp.next
:arg[-q][--quiet]
@set ".au.quiet=1"&@goto .argp.next
:arg[--force-badname][--allow-badname]
@set ".au.badname=1"&@goto .argp.next
:arg[--debug][--add-extra-groups]
@goto .argp.next
:arg[--system]
@set ".argp.err=option '--system' is not supported on Windows"&@goto .argp.fail

@rem arg: -h --help
:arg[-h][--help]
@echo(adduser [--home DIR] [--shell SHELL] [--no-create-home]
@echo([--ingroup GROUP] [--disabled-password] [--disabled-login]
@echo([--gecos GECOS] [--quiet] [--force-badname] user
@echo(   Add a normal user
@echo(
@echo(adduser --group group
@echo(   Add a user group
@echo(
@echo(adduser user group
@echo(   Add an existing user to an existing group
@call :au.clean&@goto .argp.stop

@rem arg: --version
:arg[--version]
@echo(%~n0 (banix) 0.1
@call :au.clean&@goto .argp.stop

@rem main(): N in env:ERRORLEVEL
@rem   dispatchAddUserModes()
:main
@set ".au.rc=0"
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.root
  @if NOT defined .acct.r (@echo(%~n0: Only root may add a user or group to the system.>&2&@set ".au.rc=1"&@goto main.end)
  @if "%argc%" == "0" (@echo(%~n0: Only one or two names allowed.>&2&@set ".au.rc=1"&@goto main.end)
  @if %argc% GTR 2 (@echo(%~n0: Only one or two names allowed.>&2&@set ".au.rc=1"&@goto main.end)
@set ".au.name=%argv[1]%"
  @if defined .au.group (@call :au.newgroup&@goto main.end)
  @if "%argc%" == "2" (@set ".au.g=%argv[2]%"&@call :au.join&@goto main.end)
@call :au.newuser
  :main.end
@call :au.clean&@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.clean&@set "ERRORLEVEL=%.au.rc%"&@goto .std.err.out

@rem au.newgroup(): N in env:.au.rc
@rem   createLocalGroup(nameIn.au.name)
:au.newgroup
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.group "%.au.name%"
  @if defined .acct.r (@echo(%~n0: The group `%.au.name%' already exists.>&2&@set ".au.rc=1"&@goto :eof)
@call :au.say "Adding group `%.au.name%' ..."
@set .acct.cmd=localgroup "%.au.name%" /add
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.run
  @if NOT "%.acct.rc%" == "0" (@set ".au.rc=1"&@goto :eof)
@call :au.say "Done."
@goto :eof

@rem au.join(): N in env:.au.rc
@rem   addExistingUserToExistingGroup(userIn.au.name, groupIn.au.g)
:au.join
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.user "%.au.name%"
  @if NOT defined .acct.r (@echo(%~n0: The user `%.au.name%' does not exist.>&2&@set ".au.rc=1"&@goto :eof)
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.group "%.au.g%"
  @if NOT defined .acct.r (@echo(%~n0: The group `%.au.g%' does not exist.>&2&@set ".au.rc=1"&@goto :eof)
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.member "%.au.g%" "%.au.name%"
  @if defined .acct.r (@call :au.say "The user `%.au.name%' is already a member of `%.au.g%'."&@goto :eof)
@call :au.say "Adding user `%.au.name%' to group `%.au.g%' ..."
@set .acct.cmd=localgroup "%.au.g%" "%.au.name%" /add
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.run
  @if NOT "%.acct.rc%" == "0" (@set ".au.rc=1"&@goto :eof)
@call :au.say "Done."
@goto :eof

@rem au.newUser(): N in env:.au.rc
@rem   createAccountProfilePasswordAndGecos(nameIn.au.name)
:au.newuser
@set ".au.strict=1"
  @if defined .au.badname (@set ".au.strict=")
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.valid "%.au.name%" %.au.strict%
  @if "%.acct.why%" == "regex" (@echo(%~n0: Please enter a username matching the regular expression configured>&2&@echo(via the NAME_REGEX configuration variable.  Use the `--force-badname'>&2&@echo(option to relax this check or reconfigure NAME_REGEX.>&2&@set ".au.rc=1"&@goto :eof)
  @if defined .acct.why (@echo(%~n0: To avoid problems, the username must not contain / \ [ ] : ; ^| , + ? ^< ^> * = or spaces.>&2&@set ".au.rc=1"&@goto :eof)
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.user "%.au.name%"
  @if defined .acct.r (@echo(%~n0: The user `%.au.name%' already exists.>&2&@set ".au.rc=1"&@goto :eof)
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.users.group
@set ".au.g=%.acct.ug%"
  @if defined .au.ingroup (@set ".au.g=%.au.ingroup%")
  @if defined .au.ingroup (@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.group "%.au.ingroup%")
  @if defined .au.ingroup @if NOT defined .acct.r (@echo(%~n0: The group `%.au.ingroup%' does not exist.>&2&@set ".au.rc=1"&@goto :eof)
@call :au.say "Adding user `%.au.name%' ..."
@set .acct.cmd=user "%.au.name%" /add /active:no

  @if defined .au.home (@set .acct.cmd=%.acct.cmd% /homedir:"%.au.home%")
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.run
  @if NOT "%.acct.rc%" == "0" (@set ".au.rc=1"&@goto :eof)
@set ".au.rid="
  @if NOT defined .au.nohome @if NOT defined BANIX_DRYRUN (@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.profile "%.au.name%")
  @if NOT defined .au.nohome @if NOT defined BANIX_DRYRUN (@set ".au.rid=%.acct.rid%")
  @if defined .au.rid (@call :au.say "Adding new user `%.au.name%' (%.au.rid%) with group `%.au.g%' ...") else (@call :au.say "Adding new user `%.au.name%' with group `%.au.g%' ...")
  @if NOT defined .au.nohome (@call :au.home)
  @if defined .au.ingroup (@set .acct.cmd=localgroup "%.au.ingroup%" "%.au.name%" /add)
  @if defined .au.ingroup (@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.run)
  @if NOT defined .au.nopass (@call :au.passwd)
  @if NOT defined .au.gecos.set (@call :au.chfn)
@call :au.fullname
  @if defined .au.shell (@set ".acct.v=%.au.shell%"&@call :au.meta shell)
  @if defined .au.gecos (@set ".acct.v=%.au.gecos%"&@call :au.meta gecos)
@goto :eof

@rem au.home(): void
@rem   reportProfileCreation()
:au.home
  @if defined BANIX_DRYRUN (@echo(+ CreateProfile "%.au.name%"&@goto :eof)
  @if "%.acct.rc%" == "0" (@call :au.say "Creating home directory `%.acct.path%' ..."&@goto :eof)
  @if "%.acct.rc%" == "3" (@call :au.say "The home directory `%.acct.path%' already exists.  Not copying from `/etc/skel'."&@goto :eof)
  @if "%.acct.rc%" == "4" (@echo(%~n0: Warning: PowerShell is not available, the profile will be created at first logon.>&2&@goto :eof)
@echo(%~n0: Warning: CreateProfile failed (%.acct.path%), the profile will be created at first logon.>&2
@goto :eof

@rem au.passwd(): void
@rem   setPasswordInteractivelyWithRetries()
:au.passwd
@set ".au.try=0"
  :au.passwd.again
@set /a ".au.try+=1"
  @if defined BANIX_DRYRUN (@echo(+ net user "%.au.name%" *&@goto au.passwd.ok)
@"%WinDir%\System32\net.exe" user "%.au.name%" *
  @if NOT errorlevel 1 (@goto au.passwd.ok)
@echo(passwd: Authentication token manipulation error
@echo(passwd: password unchanged
  @if %.au.try% LSS 3 (@goto au.passwd.again)
@set ".au.yn="&@set /p ".au.yn=Try again? [y/N] "
  @if /i "%.au.yn%" == "y" (@set ".au.try=0"&@goto au.passwd.again)
@goto :eof
  :au.passwd.ok
@echo(passwd: password updated successfully
  @if defined .au.nologin (@goto :eof)
@set .acct.cmd=user "%.au.name%" /active:yes
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.run
@goto :eof

@rem au.chfn(): S in env:.au.gecos
@rem   askGecosFieldsLikeChfn()
:au.chfn
@for %%F in (1 2 3 4 5) do @set ".au.f%%F="
  :au.chfn.again
@echo(Changing the user information for %.au.name%
@echo(Enter the new value, or press ENTER for the default
@call :au.ask 1 "Full Name"
@call :au.ask 2 "Room Number"
@call :au.ask 3 "Work Phone"
@call :au.ask 4 "Home Phone"
@call :au.ask 5 "Other"
@set ".au.yn="&@set /p ".au.yn=Is the information correct? [Y/n] "
  @if /i "%.au.yn%" == "n" (@goto au.chfn.again)
@set ".au.gecos=%.au.f1%,%.au.f2%,%.au.f3%,%.au.f4%,%.au.f5%"
@goto :eof
  :au.ask
@call set ".au.d=%%.au.f%~1%%"
@set ".au.v="&@set /p ".au.v=	%~2 [%.au.d%]: "
  @if NOT defined .au.v (@goto :eof)
@set ".au.v=%.au.v:"=%"
  @if defined .au.v (@set ".au.v=%.au.v:,=%")
  @if defined .au.v (@set ".au.v=%.au.v::=%")
@set ".au.f%~1=%.au.v%"
@goto :eof

@rem au.fullname(): void
@rem   copyGecosFullNameToWindows()
:au.fullname
  @if NOT defined .au.gecos (@goto :eof)

@for /f "tokens=1 delims=," %%N in ("#%.au.gecos%") do @set ".au.fn=%%N"
@set ".au.fn=%.au.fn:~1%"
  @if NOT defined .au.fn (@goto :eof)
@set .acct.cmd=user "%.au.name%" /fullname:"%.au.fn%"
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.run
@goto :eof

@rem au.meta(field): void
@rem   rememberExtraField(fieldName, valueIn.acct.v)
:au.meta
  @if defined BANIX_DRYRUN (@echo(+ db %.au.name%.%~1&@goto :eof)
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.meta "%.au.name%" %~1
@goto :eof

@rem au.say(text): void
@rem   printInformationUnlessQuiet(text)
:au.say
  @if defined .au.quiet (@goto :eof)
@echo(%~1
@goto :eof

@rem au.clean(): void
@rem   removeCommandVariables()
:au.clean
@for %%P in (.au. argv[ argk[) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@set "argc="
@goto :eof

@rem argp.parse(args...): goto main
@rem   parseCommandLineArgumentsInCallerFrame(commandLine)
:.argp.parse
@set ".argp.src=%~f0"&@set ".argp.name=%~n0"&@set ".argp.cli="
  @if NOT exist "%~f0" (@for %%E in (.cmd .bat) do @if exist "%~f0%%E" @set ".argp.src=%~f0%%E")
  :.argp.parse.init
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.begin
  @if defined .argp.err (@goto .argp.parse.fail)
  :.argp.parse.cap
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.pre
@(
  @echo on
  @for %%# in (%%#) do rem # %1 #
) >"%.argp.tmp%"
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.post
  @if defined .argp.end (@goto .argp.parse.run)
@shift /1
@goto .argp.parse.cap
  :.argp.parse.run
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.step
  @if defined .argp.err (@goto .argp.parse.fail)
  @if defined .argp.done (@goto .argp.parse.done)
@call :%.argp.hit%
  @if defined .argp.halt (@set ".argp.halt="&@goto .std.err.out)
@goto .argp.parse.run
  :.argp.parse.done
  @if defined .argp.cli (@echo(argc=%argc%&@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean&@set "ERRORLEVEL=0"&@goto .std.err.out)
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean
@goto main
  :.argp.parse.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@goto .std.err.out

@rem argp.next(): void
@rem   returnFromHandlerToParser()
:.argp.next
@goto :eof

@rem argp.stop(): void in env:.argp.halt
@rem   endProgramFromHandler()
:.argp.stop
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean all
@set ".argp.halt=1"&@goto :eof

@rem argp.take(): goto .argp.ret
@rem   takeValueForHandler()
:.argp.take
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.pop
@goto %.argp.ret%

@rem argp.peek(): goto .argp.ret
@rem   lookAtNextWordForHandler()
:.argp.peek
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.look
@goto %.argp.ret%

@rem argp.need(): void in env:.argp.halt ERRORLEVEL
@rem   failForMissingValue()
:.argp.need
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.need.err
  :.argp.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@set ".argp.halt=1"&@goto :eof

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
