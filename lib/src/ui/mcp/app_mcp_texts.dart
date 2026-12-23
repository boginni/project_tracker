import 'package:app_l10n/app_l10n.dart';
import 'package:feature_mcp_components/feature_mcp_components.dart';
import 'package:flutter/widgets.dart';

McpConnectionTextsEntity getAppMcpTexts(BuildContext context) {
  final l10n = context.l10n;

  return McpConnectionTextsEntity(
    title: l10n.agents_mcp,
    refresh: l10n.refresh,
    tryAgain: l10n.try_again,
    couldNotLoadTheAgentConnection: l10n.could_not_load_the_agent_connection,
    status: l10n.status,
    whatAgentsRead: l10n.what_agents_read,
    tools: l10n.tools,
    activity: l10n.activity,
    program: l10n.program,
    built: l10n.built,
    notBuilt: l10n.not_built,
    path: l10n.path,
    buildItWith: l10n.build_it_with,
    buildItAgainAfterChangesWith: l10n.build_it_again_after_changes_with,
    build: l10n.build,
    claudeCode: l10n.claude_code,
    registeredForEveryProject: l10n.registered_for_every_project,
    notRegistered: l10n.not_registered,
    xStarts: l10n.x_starts,
    registerItWith: l10n.register_it_with,
    register: l10n.register,
    unregister: l10n.unregister,
    connection: l10n.connection,
    sessionsRunningNowX: l10n.sessions_running_now_x,
    standardInputAndOutputNoPort: l10n.standard_input_and_output_no_port,
    eachAgentSessionStartsItsOwnCopyMessage:
        l10n.each_agent_session_starts_its_own_copy_message,
    files: l10n.files,
    activityLog: l10n.activity_log,
    editedTextsFolder: l10n.edited_texts_folder,
    copy: l10n.copy,
    commandOutput: l10n.command_output,
    theCommandFailed: l10n.the_command_failed,
    programNotBuiltSoCannotAskItMessage:
        l10n.program_not_built_so_cannot_ask_it_message,
    theProgramDidNotAnswerX: l10n.the_program_did_not_answer_x,
    xVersionYProtocolZ: l10n.x_version_y_protocol_z,
    shownWhenAnAgentConnects: l10n.shown_when_an_agent_connects,
    whatGetGuideAnswers: l10n.what_get_guide_answers,
    save: l10n.save,
    resetToDefault: l10n.reset_to_default,
    edited: l10n.edited,
    agentsReadTheNewTextWhenTheyNextConnect:
        l10n.agents_read_the_new_text_when_they_next_connect,
    offeredToAgents: l10n.offered_to_agents,
    hiddenFromAgents: l10n.hidden_from_agents,
    description: l10n.description,
    arguments: l10n.arguments,
    answer: l10n.answer,
    refused: l10n.refused,
    noAgentHasConnectedYet: l10n.no_agent_has_connected_yet,
    chooseAToolCallMessage: l10n.choose_a_tool_call_message,
    unknownClient: l10n.unknown_client,
    runningNow: l10n.running_now,
    ended: l10n.ended,
    xToolCalls: l10n.x_tool_calls,
  );
}
