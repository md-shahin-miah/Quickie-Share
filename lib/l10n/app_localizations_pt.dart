// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get calculating => 'Calculando…';

  @override
  String get almostDone => 'Quase pronto';

  @override
  String aboutSecondsLeft(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return 'Cerca de $secondsString s restantes';
  }

  @override
  String aboutMinutesLeft(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'Cerca de $minutesString min restantes';
  }

  @override
  String aboutHoursMinutesLeft(int hours, int minutes) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'Cerca de $hoursString h $minutesString min restantes';
  }

  @override
  String durationSeconds(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$secondsString segundos',
      one: '1 segundo',
    );
    return '$_temp0';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$minutesString min $secondsString s';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$hoursString h $minutesString min';
  }

  @override
  String get justNow => 'Agora mesmo';

  @override
  String minutesAgo(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'Há $minutesString min';
  }

  @override
  String get yesterday => 'Ontem';

  @override
  String get today => 'Hoje';

  @override
  String nPhotos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString fotos',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String nVideos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString vídeos',
      one: '1 vídeo',
    );
    return '$_temp0';
  }

  @override
  String nSongs(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString músicas',
      one: '1 música',
    );
    return '$_temp0';
  }

  @override
  String nFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString arquivos',
      one: '1 arquivo',
    );
    return '$_temp0';
  }

  @override
  String nOtherFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString outros arquivos',
      one: '1 outro arquivo',
    );
    return '$_temp0';
  }

  @override
  String nPeople(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString pessoas',
      one: '1 pessoa',
    );
    return '$_temp0';
  }

  @override
  String get listSeparator => ', ';

  @override
  String get language => 'Idioma';

  @override
  String get connectionHelp => 'Ajuda com a conexão';

  @override
  String get letsGetYouConnected => 'Vamos conectar você';

  @override
  String get wifi => 'Wi-Fi';

  @override
  String get on => 'Ligado';

  @override
  String get turnOn => 'Ligar';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get helpsPhonesFindEachOther => 'Ajuda os celulares a se encontrarem';

  @override
  String get nearbyDevicesAccess => 'Acesso a dispositivos próximos';

  @override
  String get notNeeded => 'Não é necessário';

  @override
  String get allowed => 'Permitido';

  @override
  String get allow => 'Permitir';

  @override
  String get location => 'Localização';

  @override
  String get quickTips => 'Dicas rápidas';

  @override
  String get tipFriendTapsReceive =>
      'Seu amigo deve abrir o Quickie e tocar em ‘Receber’.';

  @override
  String get tipKeepClose => 'Mantenha os dois celulares a até uns 10 metros.';

  @override
  String get searchAgain => 'Procurar de novo';

  @override
  String get fix => 'Corrigir';

  @override
  String get checkingYourPhone => 'Verificando seu celular…';

  @override
  String get checkedAllGood => 'Verificamos seu celular. Está tudo certo.';

  @override
  String checkedProblems(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Verificamos seu celular. $countString coisas precisam ser corrigidas.',
      one: 'Verificamos seu celular. Uma coisa precisa ser corrigida.',
    );
    return '$_temp0';
  }

  @override
  String get connectWithQrInstead => 'Conectar com um código QR';

  @override
  String get tipNotSameWifi =>
      'Não está no mesmo Wi-Fi? Deixe o Bluetooth ligado ou escaneie o código na tela ‘Receber’ do outro celular.';

  @override
  String get kindDocuments => 'Documentos';

  @override
  String get kindEbooks => 'eBooks';

  @override
  String get kindArchives => 'Arquivos compactados';

  @override
  String get kindApks => 'Arquivos APK';

  @override
  String get kindApksHint => 'Arquivos de instalação que você baixou';

  @override
  String get kindAll => 'Todos os arquivos';

  @override
  String get kindAllHint => 'Qualquer coisa no armazenamento do celular';

  @override
  String get closeSearch => 'Fechar busca';

  @override
  String get search => 'Buscar';

  @override
  String get searchByName => 'Buscar pelo nome';

  @override
  String get done => 'Concluído';

  @override
  String get send => 'Enviar';

  @override
  String get noPhotosOnPhone => 'Nenhuma foto neste celular';

  @override
  String get noVideosOnPhone => 'Nenhum vídeo neste celular';

  @override
  String get deselectAll => 'Desmarcar tudo';

  @override
  String get selectAll => 'Selecionar tudo';

  @override
  String get noMusicOnPhone => 'Nenhuma música neste celular';

  @override
  String get song => 'Música';

  @override
  String get wholeFolder => 'Pasta inteira';

  @override
  String get keepsStructure => 'Mantém a estrutura, os nomes e as datas';

  @override
  String get pickedFiles => 'Arquivos escolhidos';

  @override
  String get noAppsToSend => 'Nenhum app para enviar';

  @override
  String get allowAccess => 'Permitir acesso';

  @override
  String get noContactsOnPhone => 'Nenhum contato neste celular';

  @override
  String get noName => 'Sem nome';

  @override
  String get adding => 'Adicionando…';

  @override
  String get aMessage => 'Uma mensagem';

  @override
  String get nothingToPaste => 'Nada para colar';

  @override
  String get messageHint =>
      'Digite ou cole uma mensagem, um link ou uma senha de Wi-Fi';

  @override
  String get paste => 'Colar';

  @override
  String get clear => 'Limpar';

  @override
  String get tabPhotos => 'Fotos';

  @override
  String get tabVideos => 'Vídeos';

  @override
  String get tabApps => 'Apps';

  @override
  String get tabMusic => 'Músicas';

  @override
  String get tabContacts => 'Contatos';

  @override
  String get tabFiles => 'Arquivos';

  @override
  String get tabText => 'Texto';

  @override
  String sendToName(String name) {
    return 'Enviar para $name';
  }

  @override
  String get selectFiles => 'Selecionar arquivos';

  @override
  String nothingMatches(String query) {
    return 'Nada corresponde a \"$query\"';
  }

  @override
  String addedFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString arquivos adicionados',
      one: '1 arquivo adicionado',
    );
    return '$_temp0';
  }

  @override
  String addedFilesWithFolders(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString arquivos adicionados com as pastas',
      one: '1 arquivo adicionado com a pasta',
    );
    return '$_temp0';
  }

  @override
  String get appsAreSentAsApk =>
      'Os apps são enviados como arquivos de instalação (APK). Alguns apps da Play vêm em várias partes; o Quickie envia todas em uma pasta.';

  @override
  String get allowAccessToContacts => 'Permitir acesso aos contatos';

  @override
  String get contactsAccessExplain =>
      'O Quickie lê seus contatos só para mostrá-los aqui. Os que você marcar são enviados como um arquivo de contatos, direto para o outro celular.';

  @override
  String get sentAsOneContactFile => 'Enviado como um arquivo de contatos';

  @override
  String nTickedSentAsOneContactFile(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString marcados, enviados como um arquivo de contatos';
  }

  @override
  String get allowAccessToPhotos => 'Permitir acesso às fotos';

  @override
  String get photosAccessExplain =>
      'O Quickie só lê as fotos e vídeos que você escolher enviar.';

  @override
  String get nothingSelected => 'Nada selecionado';

  @override
  String nSelected(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString selecionados';
  }

  @override
  String sizeAndAMessage(String size) {
    return '$size e uma mensagem';
  }

  @override
  String sizeInTotal(String size) {
    return '$size no total';
  }

  @override
  String get messageEncryptedExplain =>
      'Enviada com criptografia de ponta a ponta, junto com os arquivos escolhidos. O outro celular pode copiá-la ou abrir um link com um toque.';

  @override
  String get directLinkNotAvailable =>
      'A conexão direta não está disponível neste celular';

  @override
  String get pickAtLeastOneFile => 'Escolha pelo menos um arquivo';

  @override
  String get nobodyJoinedYet => 'Ninguém entrou ainda';

  @override
  String couldNotJoinGroup(String error) {
    return 'Não foi possível entrar no grupo: $error';
  }

  @override
  String get groupShare => 'Compartilhar em grupo';

  @override
  String get leaveGroup => 'Sair do grupo';

  @override
  String get back => 'Voltar';

  @override
  String get joiningTheGroup => 'Entrando no grupo…';

  @override
  String get connectingSecurely => 'Conectando com segurança.';

  @override
  String youAreInGroup(String name) {
    return 'Você está no grupo de $name';
  }

  @override
  String keepQuickieOpenGroup(String name) {
    return 'Mantenha o Quickie aberto. Os arquivos chegam quando $name tocar em ‘Enviar’.';
  }

  @override
  String get receiving => 'Recebendo…';

  @override
  String get couldNotJoin => 'Não foi possível entrar';

  @override
  String get somethingWentWrong => 'Algo deu errado.';

  @override
  String get groupWasClosed => 'O grupo foi encerrado';

  @override
  String hostStoppedGroup(String name) {
    return '$name encerrou o grupo antes de enviar.';
  }

  @override
  String get theHost => 'O anfitrião';

  @override
  String get upTo8People => 'Até 8 pessoas';

  @override
  String get joining => 'Entrando…';

  @override
  String get invite => 'Convidar';

  @override
  String get failed => 'Falhou';

  @override
  String get declined => 'Recusado';

  @override
  String get cancelled => 'Cancelado';

  @override
  String get sending => 'Enviando…';

  @override
  String get chooseFiles => 'Escolher arquivos';

  @override
  String get waitingForPeopleToJoin => 'Aguardando pessoas entrarem';

  @override
  String get inviteToYourGroup => 'Convide para o seu grupo';

  @override
  String get inviteToGroupExplain =>
      'No celular delas: abra o Quickie, toque em ‘Receber’ e depois em \"Entrando em um grupo? Escaneie o código\". No mesmo Wi-Fi, também podem digitar o código.';

  @override
  String get differentWifiStartDirectLink =>
      'Wi-Fi diferente? Inicie uma conexão direta';

  @override
  String get friendsTapReceiveAndScan =>
      'Os amigos tocam em ‘Receber’ e escaneiam, ou digitam o código';

  @override
  String directLinkName(String name) {
    return 'Conexão direta: $name';
  }

  @override
  String joinedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Entraram ($countString)';
  }

  @override
  String get everyoneGetsFilesAtOnce =>
      'Todos recebem os arquivos ao mesmo tempo. Ninguém espera na fila.';

  @override
  String get sendingToEveryone => 'Enviando para todos';

  @override
  String sendToNPeople(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviar para $countString pessoas',
      one: 'Enviar para 1 pessoa',
    );
    return '$_temp0';
  }

  @override
  String get history => 'Histórico';

  @override
  String get clearAll => 'Limpar tudo';

  @override
  String get all => 'Todos';

  @override
  String get sent => 'Enviado';

  @override
  String get received => 'Recebido';

  @override
  String get nothingHereYet => 'Nada aqui ainda';

  @override
  String get clearHistoryQ => 'Limpar histórico?';

  @override
  String get clearHistoryExplain =>
      'Isso remove a lista deste celular. Seus arquivos não são apagados.';

  @override
  String get keep => 'Manter';

  @override
  String get sendAgain => 'Enviar de novo';

  @override
  String get earlier => 'Antes';

  @override
  String sentToName(String name) {
    return 'Enviado para $name';
  }

  @override
  String receivedFromName(String name) {
    return 'Recebido de $name';
  }

  @override
  String get historyEmptyExplain =>
      'As transferências que você envia e recebe aparecem aqui, só neste celular.';

  @override
  String get filesNoLongerOnPhone =>
      'Estes arquivos não estão mais neste celular.';

  @override
  String nFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString falharam';
  }

  @override
  String get home => 'Início';

  @override
  String get settings => 'Configurações';

  @override
  String get receive => 'Receber';

  @override
  String get friends => 'Amigos';

  @override
  String get tapToSendInOneStep => 'Toque para enviar em um passo';

  @override
  String get recentTransfers => 'Transferências recentes';

  @override
  String get seeAll => 'Ver tudo';

  @override
  String get scanTheirCode => 'Escanear o código';

  @override
  String get showMyCode => 'Mostrar meu código';

  @override
  String get phoneClone => 'Clonar celular';

  @override
  String get shareToPc => 'Enviar ao PC';

  @override
  String get toIphone => 'Para iPhone';

  @override
  String get add => 'Adicionar';

  @override
  String deviceReadyToShare(String device) {
    return '$device · Pronto para compartilhar';
  }

  @override
  String get yourTransfersShowHere => 'Suas transferências vão aparecer aqui.';

  @override
  String get addAFriend => 'Adicionar amigo';

  @override
  String get addFriendExplain =>
      'Envie ou receba uma vez e deixe \"Salvar como amigo\" ligado. Da próxima vez você envia com um toque, e eles encontram você sem abrir ‘Receber’.';

  @override
  String get friendsYouSaveAppearHere =>
      'Os amigos que você salvar aparecem aqui, um toque para enviar.';

  @override
  String get getStarted => 'Começar';

  @override
  String get freeForeverNoSignup => 'Grátis para sempre · Sem cadastro';

  @override
  String get shareFilesInAFlash => 'Compartilhe arquivos num instante';

  @override
  String get welcomeTagline =>
      'Envie fotos, vídeos e arquivos grandes para celulares por perto. Sem internet nem dados móveis.';

  @override
  String get superFast => 'Super rápido';

  @override
  String get noInternet => 'Sem internet';

  @override
  String get noAds => 'Sem anúncios';

  @override
  String get editYourProfile => 'Editar seu perfil';

  @override
  String get setUpYourProfile => 'Configure seu perfil';

  @override
  String get friendsSeeThis =>
      'Seus amigos veem isto quando você compartilha com eles.';

  @override
  String get pickAColour => 'Escolha uma cor';

  @override
  String get yourName => 'Seu nome';

  @override
  String get save => 'Salvar';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get shownAs => 'Aparece como ';

  @override
  String get nearbyDevices => 'Dispositivos próximos';

  @override
  String get nearbyDevicesExplain =>
      'Encontrar e conectar celulares ao seu redor';

  @override
  String get photosAndFiles => 'Fotos e arquivos';

  @override
  String get photosAndFilesExplain => 'Para você escolher o que enviar';

  @override
  String get allowAndContinue => 'Permitir e continuar';

  @override
  String get maybeLater => 'Talvez depois';

  @override
  String get allowAccessToShare => 'Permita o acesso para compartilhar';

  @override
  String get permissionsExplain =>
      'O Quickie precisa de duas permissões para encontrar celulares por perto e enviar seus arquivos.';

  @override
  String get privacyPromise =>
      'O Quickie nunca rastreia sua localização nem coleta seus dados. Os arquivos vão só para o celular que você escolher.';

  @override
  String stepOf(int step, int total) {
    final intl.NumberFormat stepNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String stepString = stepNumberFormat.format(step);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$stepString de $totalString';
  }

  @override
  String get oldPhone => 'Celular antigo';

  @override
  String get connected => 'Conectado';

  @override
  String get chooseNewPhone => 'Escolher celular novo';

  @override
  String get newPhone => 'Celular novo';

  @override
  String get tapToPick => 'Toque para escolher';

  @override
  String get chooseWhatToCopy => 'Escolha o que copiar';

  @override
  String get tapToAllowAccess => 'Toque para permitir o acesso';

  @override
  String get messages => 'Mensagens';

  @override
  String get comingSoon => 'Em breve';

  @override
  String get tapToPickFiles => 'Toque para escolher arquivos';

  @override
  String get choosePhone => 'Escolher celular';

  @override
  String get startClone => 'Iniciar clonagem';

  @override
  String get sameWifiFastest => 'Mesmo Wi-Fi, mais rápido';

  @override
  String get directLink => 'Conexão direta';

  @override
  String nItems(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString itens',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String nAppsFromPlay(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString apps · da Play Store',
      one: '1 app · da Play Store',
    );
    return '$_temp0';
  }

  @override
  String get appsReinstalledFromPlay =>
      'Os apps são reinstalados direto da Play Store.';

  @override
  String get gettingFilesReady => 'Preparando os arquivos…';

  @override
  String sizeToCopy(String size) {
    return '$size para copiar';
  }

  @override
  String aboutMinutesNothingUploaded(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'Cerca de $minutesString min · nada é enviado para a nuvem';
  }

  @override
  String get connectYourNewPhone => 'Conecte seu celular novo';

  @override
  String get connectNewPhoneExplain =>
      'No celular novo, instale o Quickie, abra e toque em ‘Receber’.';

  @override
  String get scanNewPhonesCode => 'Escanear o código do celular novo';

  @override
  String get reinstallYourApps => 'Reinstale seus apps';

  @override
  String get installed => 'Instalado';

  @override
  String get get => 'Instalar';

  @override
  String couldNotReadAppList(String error) {
    return 'Não foi possível ler a lista de apps: $error';
  }

  @override
  String get everyAppAlreadyHere =>
      'Todos os apps do celular antigo já estão aqui.';

  @override
  String appsMissingExplain(int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$countString de $totalString apps ainda não estão neste celular. Cada um abre na Play Store, para você receber a versão mais recente e segura.';
  }

  @override
  String get chooseNewPhoneFirst => 'Escolha primeiro o celular novo';

  @override
  String get nothingToCopy => 'Nada para copiar';

  @override
  String get mobileDataSaved => 'Dados móveis economizados';

  @override
  String get filesShared => 'Arquivos compartilhados';

  @override
  String get saveLocation => 'Local para salvar';

  @override
  String get quickieFolder => 'Pasta do Quickie';

  @override
  String get ok => 'OK';

  @override
  String get darkMode => 'Modo escuro';

  @override
  String get privacyAndSecurity => 'Privacidade e segurança';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get aboutQuickie => 'Sobre o Quickie';

  @override
  String get edit => 'Editar';

  @override
  String saveLocationExplain(String path) {
    return 'Os arquivos recebidos são salvos em:\n\n$path\n\nFotos, vídeos, músicas e outros arquivos ficam cada um na sua pasta, e as pastas recebidas mantêm a estrutura.';
  }

  @override
  String openInBrowser(String url) {
    return 'Abra $url em um navegador';
  }

  @override
  String get ourCommitments => 'Nossos compromissos';

  @override
  String get commitNoAds => 'A tela de transferência nunca terá anúncios.';

  @override
  String get commitNoAccount =>
      'Nunca vamos exigir uma conta para transferir um arquivo.';

  @override
  String get commitNoTracking =>
      'Nunca vamos rastrear sua localização. O Android 12 ou anterior pede essa permissão só para abrir uma conexão direta, e o Quickie nunca a lê.';

  @override
  String get commitNoUpload =>
      'Nunca vamos enviar seus arquivos para um servidor que você não escolheu.';

  @override
  String get commitNoSelling =>
      'Nunca vamos vender, intermediar ou compartilhar seus dados, e não há dados para vender.';

  @override
  String get commitChangelog =>
      'Se algo disso mudar, o registro de mudanças avisa antes do lançamento.';

  @override
  String get privacyP2pTitle => 'Arquivos vão de celular para celular';

  @override
  String get privacyP2pBody =>
      'Sem upload, sem retransmissão e sem cache. Os arquivos nunca passam por um servidor.';

  @override
  String get privacyE2eTitle => 'Criptografia de ponta a ponta';

  @override
  String get privacyE2eBody =>
      'Cada transferência usa chaves X25519 novas e ChaCha20-Poly1305. As duas telas mostram o mesmo código de 4 dígitos para você confirmar que ninguém está no meio.';

  @override
  String get privacyCheckedTitle => 'Verificado na chegada';

  @override
  String get privacyCheckedBody =>
      'Cada arquivo é verificado com SHA-256. Um arquivo que não confere é buscado de novo, nunca entregue corrompido.';

  @override
  String get privacyNoAccountTitle => 'Sem conta, sem rastreamento';

  @override
  String get privacyNoAccountBody =>
      'Sem e-mail, sem número de telefone, sem análise dos seus arquivos. A identidade do seu aparelho é uma chave criada neste celular.';

  @override
  String get privacyHistoryTitle => 'Seu histórico fica aqui';

  @override
  String get privacyHistoryBody =>
      'O histórico de transferências e os amigos ficam só neste celular. Limpe quando quiser.';

  @override
  String get versionLine =>
      'Versão 1.0 · Sem anúncios. Sem conta. Sem internet.';

  @override
  String get transferEngineNote =>
      'O mecanismo de transferência (protocolo, criptografia, retomada) é um módulo de código aberto separado no repositório deste app.';

  @override
  String get noFriendsYet =>
      'Nenhum amigo ainda. Depois de uma transferência, deixe \"Salvar como amigo\" ligado e eles aparecerão aqui.';

  @override
  String get friendsExplain =>
      'Amigos veem este celular sem você abrir ‘Receber’. Os arquivos deles ainda pedem permissão, a menos que você escolha Sempre aceitar.';

  @override
  String get phone => 'Celular';

  @override
  String get alwaysAccept => 'Sempre aceitar';

  @override
  String get remove => 'Remover';

  @override
  String get transfer => 'Transferência';

  @override
  String get sendingTitle => 'Enviando';

  @override
  String get receivingTitle => 'Recebendo';

  @override
  String get pause => 'Pausar';

  @override
  String get resume => 'Retomar';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get retryNow => 'Tentar agora';

  @override
  String get addMore => 'Adicionar mais';

  @override
  String get close => 'Fechar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get cancelTransferQ => 'Cancelar transferência?';

  @override
  String get keepGoing => 'Continuar';

  @override
  String get cancelTransfer => 'Cancelar transferência';

  @override
  String get you => 'Você';

  @override
  String get reconnecting => 'Reconectando';

  @override
  String get waiting => 'Aguardando';

  @override
  String get connecting => 'Conectando';

  @override
  String get connectingEllipsis => 'Conectando…';

  @override
  String get reconnectingEllipsis => 'Reconectando…';

  @override
  String get stopped => 'Parado';

  @override
  String get connectionLostSafe =>
      'Conexão perdida. Seus arquivos estão seguros.';

  @override
  String get notSent => 'Não enviado';

  @override
  String get transferWasCancelled => 'A transferência foi cancelada.';

  @override
  String get checking => 'Verificando';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Arquivos ($countString)';
  }

  @override
  String nDone(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString concluídos';
  }

  @override
  String nReceived(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString recebidos';
  }

  @override
  String notVisibleSendFromHome(String name) {
    return '$name não está visível agora. Envie de novo pelo Início.';
  }

  @override
  String cancelSendExplain(String name) {
    return 'Os arquivos que $name já recebeu ficam no celular dele.';
  }

  @override
  String get cancelReceiveExplain =>
      'Os arquivos já recebidos ficam na sua pasta do Quickie.';

  @override
  String pausedBy(String name) {
    return 'Pausado por $name';
  }

  @override
  String get paused => 'Pausado';

  @override
  String waitingForAccept(String name) {
    return 'Aguardando $name aceitar';
  }

  @override
  String get askThemToTapAccept => 'Peça para tocarem em ‘Aceitar’.';

  @override
  String checkTheirCode(String code) {
    return 'Confira se o celular deles mostra o código $code.';
  }

  @override
  String reconnectingExplain(String size) {
    return 'O Quickie está reconectando e vai continuar a partir de $size. Não precisa começar de novo.';
  }

  @override
  String filesArrivedOf(int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$countString de $totalString arquivos chegaram';
  }

  @override
  String get transferStopped => 'Transferência interrompida';

  @override
  String peerDeclined(String name) {
    return '$name recusou.';
  }

  @override
  String sizeOf(String transferred, String size) {
    return '$transferred de $size';
  }

  @override
  String pausedPercent(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Pausado $percentString%';
  }

  @override
  String get size => 'Tamanho';

  @override
  String get speed => 'Velocidade';

  @override
  String get savedInDownloadQuickie =>
      'Salvo em Download/Quickie. Toque em um arquivo para abrir.';

  @override
  String get nextTimeConnectInstantly =>
      'Da próxima vez a conexão é instantânea.';

  @override
  String get sendMoreFiles => 'Enviar mais arquivos';

  @override
  String get backToHome => 'Voltar ao início';

  @override
  String get importContacts => 'Importar contatos';

  @override
  String get reinstallApps => 'Reinstalar apps';

  @override
  String get messageSent => 'Mensagem enviada!';

  @override
  String get messageReceived => 'Mensagem recebida!';

  @override
  String get transferComplete => 'Transferência concluída!';

  @override
  String toName(String name) {
    return 'Para $name';
  }

  @override
  String fromName(String name) {
    return 'De $name';
  }

  @override
  String filesSentToIn(int count, String name, String time) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString arquivos enviados para $name em $time',
      one: '1 arquivo enviado para $name em $time',
    );
    return '$_temp0';
  }

  @override
  String filesReceivedFromIn(int count, String name, String time) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString arquivos recebidos de $name em $time',
      one: '1 arquivo recebido de $name em $time',
    );
    return '$_temp0';
  }

  @override
  String savedAsFriend(String name) {
    return '$name está salvo como amigo';
  }

  @override
  String saveAsFriend(String name) {
    return 'Salvar $name como amigo';
  }

  @override
  String get sendTo => 'Enviar para';

  @override
  String get groupShareLower => 'Compartilhar em grupo';

  @override
  String get scanQr => 'Escanear QR';

  @override
  String get messageWord => 'mensagem';

  @override
  String get searchingNearbyPhones => 'Procurando celulares por perto…';

  @override
  String get tapAPhoneToSend => 'Toque em um celular para enviar';

  @override
  String nearbyPhonesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Celulares por perto ($countString)';
  }

  @override
  String get askFriendOpenReceive =>
      'Peça ao seu amigo para abrir o Quickie e tocar em ‘Receber’. Celulares no mesmo Wi-Fi aparecem em um ou dois segundos; os outros aparecem via Bluetooth.';

  @override
  String get cantFindFriend => 'Não encontra seu amigo? ';

  @override
  String get getHelp => 'Obter ajuda';

  @override
  String get friendBadge => 'AMIGO';

  @override
  String get orLetThemScan => 'Ou deixe escanearem o seu código';

  @override
  String get worksWithoutSameWifi => 'Funciona mesmo sem o mesmo Wi-Fi';

  @override
  String get joiningGroupScan => 'Entrando em um grupo? Escaneie o código';

  @override
  String get receiveFromIphoneOrPc => 'Receber de iPhone ou PC';

  @override
  String get waitingForSender => 'Aguardando quem envia…';

  @override
  String askFriendTapSendAndPick(String name) {
    return 'Peça ao seu amigo para tocar em ‘Enviar’ e escolher $name';
  }

  @override
  String get notVisibleTapReceiveAgain =>
      'Não visível. Volte e toque em ‘Receber’ de novo.';

  @override
  String visibleFor(String time) {
    return 'Visível para celulares por perto por $time';
  }

  @override
  String couldNotStartReceiving(String error) {
    return 'Não foi possível começar a receber: $error';
  }

  @override
  String get scanAQuickieCode => 'Escanear um código do Quickie';

  @override
  String get orTypeTheirCode => 'Ou digite o código deles';

  @override
  String get connect => 'Conectar';

  @override
  String get thatIsGroupCode =>
      'Esse é um código de grupo. Escaneie o código ‘Receber’ do celular novo.';

  @override
  String get cameraOffTypeCode =>
      'O acesso à câmera está desligado. Você ainda pode digitar o código abaixo.';

  @override
  String get typeCodeExplain =>
      'As 6 letras e números abaixo do código QR. Funciona quando vocês estão no mesmo Wi-Fi.';

  @override
  String get decline => 'Recusar';

  @override
  String get accept => 'Aceitar';

  @override
  String wantsToSendYou(String name) {
    return '$name quer enviar para você';
  }

  @override
  String checkPhoneShowsSameCode(String name) {
    return 'Confira se o celular de $name mostra o mesmo código';
  }

  @override
  String alwaysAcceptFrom(String name) {
    return 'Sempre aceitar arquivos de $name';
  }

  @override
  String notEnoughSpace(String size) {
    return 'Sem espaço suficiente: $size livres.';
  }

  @override
  String get savesToQuickieFolder => 'Salva na pasta do Quickie';

  @override
  String savesToQuickieFolderFree(String size) {
    return 'Salva na pasta do Quickie · $size livres';
  }

  @override
  String peerCancelledTransfer(String name) {
    return '$name cancelou a transferência';
  }

  @override
  String get messageTitle => 'Mensagem';

  @override
  String get messageCopied => 'Mensagem copiada';

  @override
  String get copy => 'Copiar';

  @override
  String get noAppForLink => 'Nenhum app aqui consegue abrir este link';

  @override
  String get openLink => 'Abrir link';

  @override
  String get computerWord => 'computador';

  @override
  String get needsNearbyForDirectLink =>
      'O Quickie precisa da permissão Dispositivos próximos para iniciar uma conexão direta.';

  @override
  String get sendToIphone => 'Enviar para iPhone';

  @override
  String get sendFilesToAnyIphone => 'Envie arquivos para qualquer iPhone';

  @override
  String get sendFilesToAnyComputer =>
      'Envie arquivos para qualquer computador';

  @override
  String get noAppToInstallIphone =>
      'Nada para instalar. Funciona no Safari de qualquer iPhone ou iPad.';

  @override
  String get noAppToInstallPc =>
      'Nada para instalar. Funciona em qualquer navegador no Windows, Mac ou iPhone.';

  @override
  String couldNotStart(String error) {
    return 'Não foi possível iniciar: $error';
  }

  @override
  String get browserConnected =>
      'Conectado · o navegador já pode enviar e salvar arquivos';

  @override
  String waitingForDeviceToConnect(String device) {
    return 'Aguardando o $device se conectar…';
  }

  @override
  String sharingFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compartilhando $countString arquivos',
      one: 'Compartilhando 1 arquivo',
    );
    return '$_temp0';
  }

  @override
  String nSaved(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString salvos';
  }

  @override
  String get receivedFromBrowser => 'Recebido do navegador';

  @override
  String get changeFilesToShare => 'Trocar arquivos compartilhados';

  @override
  String get chooseFilesToShare => 'Escolher arquivos para compartilhar';

  @override
  String connectDeviceToWifi(String device) {
    return 'Conecte o $device ao seu Wi-Fi';
  }

  @override
  String get noSharedWifiJoin => 'Sem Wi-Fi em comum? Entre em ';

  @override
  String get passwordInline => ', senha ';

  @override
  String scanWithCameraToJoin(String device) {
    return 'Escaneie com a câmera do $device para entrar';
  }

  @override
  String get noSharedWifiStartDirectLink =>
      'Sem Wi-Fi em comum? Inicie uma conexão direta';

  @override
  String get connectToWifiFirst => 'Conecte-se a um Wi-Fi primeiro';

  @override
  String get addressCopied => 'Endereço copiado';

  @override
  String ifThatDoesNotOpen(String addresses) {
    return 'Se não abrir, tente $addresses';
  }

  @override
  String orScanWithCameraToOpen(String device) {
    return 'Ou escaneie com a câmera do $device para abrir';
  }

  @override
  String get dragAndDropFiles => 'Arraste e solte arquivos para compartilhar';

  @override
  String get openThisAddress => 'Abra este endereço no navegador';

  @override
  String get computerName => 'Computador';

  @override
  String get transferringFiles => 'Transferindo arquivos';

  @override
  String couldNotJoinDirectLink(String name, String ssid) {
    return 'Não foi possível entrar na conexão direta de $name. Tente entrar em $ssid nas configurações de Wi-Fi.';
  }

  @override
  String get noPhoneWithCode =>
      'Nenhum celular com esse código por perto. Os dois celulares precisam estar no mesmo Wi-Fi para usar um código; se não, escaneie o código QR.';

  @override
  String get pickFileOrMessage =>
      'Escolha pelo menos um arquivo ou escreva uma mensagem';

  @override
  String get notAQuickieCode => 'Este não é um código do Quickie';

  @override
  String get codesHaveSix => 'Os códigos têm 6 letras e números';

  @override
  String filesAndAMessage(String files) {
    return '$files e uma mensagem';
  }

  @override
  String get quickTools => 'Ferramentas rápidas';

  @override
  String notNearbyAskReceive(String name) {
    return '$name não está por perto. Peça para abrir o Quickie e tocar em ‘Receber’.';
  }

  @override
  String joinTheirHotspot(String name) {
    return 'O roteador de $name está ligado. Conecte-se a ele nas configurações de Wi-Fi e envie de novo.';
  }

  @override
  String get phoneHotspotOnReceive =>
      'Seu roteador está ligado. Seu amigo pode se conectar a ele nas configurações de Wi-Fi e então você aparece na tela ‘Enviar’ dele.';

  @override
  String get phoneHotspotOnGroup =>
      'Seu roteador já está ligado. Peça para todos se conectarem a ele nas configurações de Wi-Fi; depois podem escanear ou digitar o código.';

  @override
  String get phoneHotspotOnWeb =>
      'Seu roteador já está ligado. Conecte o computador a ele e abra o endereço abaixo.';

  @override
  String get errClosed => 'O outro celular encerrou a conexão';

  @override
  String get errWrongPhone => 'Este não é o celular que você escolheu';

  @override
  String get errNoCode => 'Esse código não está mais ativo. Peça o atual.';

  @override
  String get errNotQuickie => 'Esse não é um celular com Quickie';

  @override
  String get errOldVersion => 'O outro celular precisa atualizar o Quickie';

  @override
  String get errGroupUnreachable => 'Não foi possível alcançar o grupo';

  @override
  String get errSenderCancelled => 'Quem enviava cancelou';

  @override
  String get errConnectionLost => 'Conexão perdida';

  @override
  String get errYouCancelled => 'Você cancelou';

  @override
  String get errNoAddress => 'O outro celular não foi encontrado nesta rede';

  @override
  String get errOtherCancelled => 'O outro celular cancelou';

  @override
  String get errNotVisible =>
      'O outro celular não está visível. Peça para tocar em ‘Receber’.';

  @override
  String get errNoSpace => 'O outro celular não tem espaço suficiente';

  @override
  String get errDeclined => 'O outro celular recusou';

  @override
  String get errNotReceiving => 'O outro celular não está recebendo agora';

  @override
  String get errUnreachable => 'Não foi possível alcançar o outro celular';

  @override
  String get errTimeout => 'O outro celular não respondeu a tempo';

  @override
  String errNotVerified(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString arquivos não puderam ser verificados',
      one: '1 arquivo não pôde ser verificado',
    );
    return '$_temp0';
  }

  @override
  String errConnectionProblem(String detail) {
    return 'Problema na conexão: $detail';
  }

  @override
  String errCouldNotRead(String what) {
    return 'Não foi possível ler $what';
  }

  @override
  String errSomethingWrong(String detail) {
    return 'Algo deu errado: $detail';
  }

  @override
  String joinHotspotExplain(String device) {
    return 'No $device, conecte-se ao Wi-Fi deste celular: escaneie o código com a câmera ou digite o nome e a senha abaixo nas configurações de Wi-Fi.';
  }

  @override
  String get wifiNameLabel => 'Nome do Wi-Fi';

  @override
  String get wifiPasswordLabel => 'Senha';

  @override
  String copiedValue(String label) {
    return '$label copiado';
  }

  @override
  String get shareQuickie => 'Share Quickie';

  @override
  String get otherPhoneWord => 'other phone';

  @override
  String get inviteHeading => 'Send Quickie to a phone that doesn\'t have it';

  @override
  String get inviteSubtitle =>
      'No internet or Play Store needed: the other phone downloads Quickie from this phone and installs it.';

  @override
  String get inviteInstallStep =>
      'Tap Save, then open the downloaded file to install. Android may ask to allow installs from the browser.';

  @override
  String get inviteSplitInstall =>
      'This copy of Quickie can\'t be passed on (it was installed in parts). Ask them to get Quickie from the Play Store.';

  @override
  String get shareQuickieHint => 'Friend doesn\'t have Quickie? Share it';

  @override
  String get saveDownload => 'Download folder';

  @override
  String get saveDocuments => 'Documents folder';

  @override
  String get saveSdCard => 'SD card';

  @override
  String get sdCardNote =>
      'Kept in Quickie\'s folder on the card; removed if Quickie is uninstalled.';

  @override
  String get saveLocationSubfolders =>
      'Photos, videos, music and other files each get their own folder inside, and folders you receive keep their structure.';

  @override
  String savingNowIn(String path) {
    return 'Saving now in $path';
  }

  @override
  String get showWifiNameAndPassword =>
      'Can\'t scan? Show Wi-Fi name and password';

  @override
  String get joinByHandTitle => 'Join this phone\'s Wi-Fi';

  @override
  String get joinByHandExplain =>
      'On the other phone, open Wi-Fi settings, pick this network and type the password. Then open Quickie and tap Send: this phone appears.';

  @override
  String get highSpeedMode => 'High-speed mode';

  @override
  String get highSpeedModeHint => '5 GHz Wi-Fi Direct';

  @override
  String get soundWhenDone => 'Sound when done';

  @override
  String get bluetoothSpeedTip =>
      'Tip: turning Bluetooth off can make the transfer faster.';

  @override
  String get turnOff => 'Turn off';

  @override
  String get hotspotOpening => 'Abrindo o hotspot…';

  @override
  String get hotspotOn => 'Hotspot ligado';

  @override
  String get hotspotOff => 'Hotspot desligado';

  @override
  String get hotspotNeedsLocation =>
      'O Android precisa da Localização ligada para abrir o hotspot.';

  @override
  String get hotspotNeedsPermission => 'Permita que o Quickie abra o hotspot.';

  @override
  String get hotspotOtherOn =>
      'Outro hotspot está ligado. Desligue-o e tente de novo.';

  @override
  String get hotspotBlocked => 'Hotspots estão bloqueados neste celular.';

  @override
  String get hotspotNoChannel =>
      'Nenhum canal de Wi-Fi livre agora. Tente de novo.';

  @override
  String get hotspotUnsupported =>
      'Este celular não consegue abrir um hotspot. Use o mesmo Wi-Fi.';

  @override
  String get hotspotFailed => 'O hotspot não abriu. Tente de novo.';

  @override
  String get show => 'Ver';

  @override
  String get turnOnToConnect => 'Ligue isto para conectar';

  @override
  String get turnOnReceiveExplain =>
      'Para o outro celular encontrar você e entrar no seu hotspot.';

  @override
  String get turnOnSendExplain =>
      'Para o Quickie encontrar celulares por perto e se conectar a eles.';

  @override
  String get locationAccess => 'Acesso à localização';

  @override
  String get locationForHotspotExplain =>
      'O Android precisa disso para abrir um hotspot. O Quickie nunca lê onde você está.';

  @override
  String get locationForScanExplain =>
      'O Android precisa disso para encontrar celulares por Bluetooth. O Quickie nunca lê onde você está.';

  @override
  String get locationSwitchExplain =>
      'Ligue a Localização. Você pode desligá-la de novo depois.';

  @override
  String get wifiToJoinExplain =>
      'Necessário para entrar no hotspot do outro celular';

  @override
  String get turnOnAll => 'Ligar tudo';

  @override
  String get skip => 'Pular';

  @override
  String get permissionsExplainMany =>
      'O Quickie precisa destas permissões para encontrar celulares por perto e enviar seus arquivos.';

  @override
  String get hotspotStopped => 'O hotspot foi fechado. Tente de novo.';

  @override
  String get receivedAppsHint =>
      'Toque em Instalar. O Android pede confirmação antes de instalar qualquer coisa.';

  @override
  String joiningHotspotTitle(String name) {
    return 'Entrando no hotspot de $name';
  }

  @override
  String get joiningHotspotBody =>
      'Se o Android pedir para conectar, toque em Conectar.';

  @override
  String get hotspotWifiOn =>
      'Este celular não consegue abrir um hotspot com o Wi-Fi ligado. Desligue o Wi-Fi para receber.';

  @override
  String get turnOffWifi => 'Desligar Wi-Fi';

  @override
  String get install => 'Instalar';

  @override
  String appInstalled(String name) {
    return '$name instalado';
  }

  @override
  String get allowInstallApps =>
      'Ative \"Permitir desta fonte\" para o Quickie e toque em Instalar de novo.';

  @override
  String couldNotInstallApp(String name, String reason) {
    return 'Não foi possível instalar $name: $reason';
  }

  @override
  String moreAppsInHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count apps no Histórico',
      one: 'Mais 1 app no Histórico',
    );
    return '$_temp0';
  }

  @override
  String get phoneStorage => 'Armazenamento do celular';

  @override
  String get phoneStorageHint => 'Navegue por todas as pastas';

  @override
  String get internalStorage => 'Armazenamento interno';

  @override
  String get folderEmpty => 'Esta pasta está vazia';

  @override
  String addSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar $count itens',
      one: 'Adicionar 1 item',
    );
    return '$_temp0';
  }

  @override
  String get allowAllFilesTitle => 'Permitir acesso a todos os arquivos';

  @override
  String get allowAllFilesExplain =>
      'Para navegar pelas pastas do celular e enviar qualquer arquivo, ative \"Permitir acesso para gerenciar todos os arquivos\" para o Quickie na próxima tela. O Quickie só lê os arquivos que você escolher enviar.';
}
