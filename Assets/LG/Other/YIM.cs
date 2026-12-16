using System;
using System.Collections;
using System.Collections.Generic;
//using GDP.ClientEngine.Plugins;
using LG;
using UnityEngine;
//using YIMEngine;

/*

public class YIM : MonoBehaviour,
	LoginListen,
	MessageListen,
	ChatRoomListen,
	AudioPlayListen,
	ContactListen,
	LocationListen,
	ReconnectListen,
	DownloadListen,
	NoticeListen
{
	public class YimMessage
	{
		public ulong id;
		public ChatroomItem citem;
		public string textContent;
		public string filePath;
		public string sender;
		public string reciver;
		public string target;
		public int status; //假设0发送中，1发送成功，2发送失败
		public ChatType chatType;
	}

	public static YIM Instance { get; private set; }

	//当前房间ID
	private string RoomNow;

	//服务器房间ID
	public string ServerRoom="Server";

	//聊天缓存
	public Dictionary<ulong, YimMessage> MessageCahceList = new Dictionary<ulong, YimMessage>();

	// Use this for initialization
	void Awake ()
	{
		Instance = this;

		//注册回调
		IMAPI.Instance().SetLoginListen(this);
		IMAPI.Instance().SetMessageListen(this);
		IMAPI.Instance().SetChatRoomListen(this);
		IMAPI.Instance().SetAudioPlayListen(this);
		IMAPI.Instance().SetContactListen(this);
		IMAPI.Instance().SetLocationListen(this);
		IMAPI.Instance().SetReconnectListen(this);
		IMAPI.Instance().SetDownloadListen(this);

		//初始化
		IMAPI.Instance().Init("YOUMEA09CE297F469D3E0C6D7BB829216C28F7BE72145", "trfpt7vEIas1HabbjZRCDIlsp7E1LaPWS6pUB+/Rt5lkhahX4yDwlgZ+mzHyXNTimzN/k8SmLeqKjOI3t0HYg2wuTN+mGCMUszV6hHwtqCQWM162fVYncP5wLtwsV6XpCpnJNsaeFRhrlBYstTvCd/Ga4IQzotjI0ZFdbHyUZCsBAAE=",ServerZone.China);

		DontDestroyOnLoad(gameObject);
	}

	public static string Hexie(string t)
	{
		string targetWord = t;
		string outputWord = "";
		
		// 使用默认字库
		MaskWord.IReplaceWord(targetWord, ref outputWord);

		return outputWord;
	}

	/// <summary>
	/// 初始化盛大屏蔽字
	/// </summary>
	public void InitSdPinbizi()
	{

		// 设置屏蔽字库所有文件的地址目录
		//string dictPath = Application.persistentDataPath + "/默认屏蔽字库.txt";  // 中文名字测试
		string dictPath = Application.persistentDataPath + "/mw_default.txt";  // 建议使用英文
		// IInit 内部不会创建目录结构，请确保目录结构存在！
		//string dictPath = Application.persistentDataPath + "/盛大游戏/辐射避难所OL/mw_default.txt";

		// 设置字典树查找时可忽略的特殊字符
		string specialChars = "-.,，。";
		//string specialChars = "";

		// 设置屏蔽字库服务器地址
		//string dictURL = "http://gdc.taodu.com";  // 无法连接的网址测试！！！
		string dictURL = "http://gdc.jijiagames.com/maskword";  // 可以连接的外网地址
		//string dictURL = "http://172.30.10.155/maskword";  // 可以连接的内网地址

		// 初始化测试
		int res = MaskWord.IInit(specialChars, dictPath, dictURL);  // 默认异步测试
		//int res = MaskWord.IInit(specialChars, dictPath, dictURL, false);  // 同步测试
		//int res = MaskWord.IInit("", "", "");  // 极端测试

		if (res > 0)
		{
			Debug.Log("Init Success.");
		}
		else
			Debug.Log("Init Failed.");
	}

	/// <summary>
	/// 登录
	/// </summary>
	public void Login()
	{
		//初始化盛大屏蔽字
		InitSdPinbizi();



		GB.LogError("login");
		ErrorCode errorcode = IMAPI.Instance().Login(LocalInfoMgr.Info.UserID.ToString()+"_"+ NetMgr.GlogFields[NetMgr.GLOG_SCHANNEL].Invoke(), "123456");
		//ErrorCode errorcode = IMAPI.Instance().Login(LocalInfoMgr.Info.UserID.ToString(), "123456");
		GB.Log("sendmessage: " + "errorcode: " + errorcode);
	}
	/// <summary>
	/// 登出
	/// </summary>
	public void Logout()
	{
		IMAPI.Instance().Logout();
	}

	/// <summary>
	/// 获取最近联系人
	/// </summary>
	public void GetPrivateTalkListHistory()
	{
		IMAPI.Instance().GetHistoryContact();
	}
	/// <summary>
	/// 获取某人历史记录
	/// </summary>
	public void GetPrivateTalkHistory(string friendId)
	{
		IMAPI.Instance().QueryHistoryMessage(friendId, ChatType.PrivateChat,0,50,0);
	}

	/// <summary>
	/// 获取房间历史记录
	/// </summary>
	public void GetRoomTalkHistory(string roomId)
	{


		IMAPI.Instance().QueryRoomHistoryMessageFromServer(roomId, 20, 0);
	}

	/// <summary>
	/// 清除某人历史记录
	/// </summary>
	public void DelPrivateTalkHistory(string friendId)
	{
		IMAPI.Instance().DeleteHistoryMessageByTarget(friendId, ChatType.PrivateChat, 0, 0);
	}

	/// <summary>
	/// 清除某条聊天记录
	/// </summary>
	public void DelPrivateTalkId(ulong messageID)
	{
		IMAPI.Instance().DeleteHistoryMessageByID(messageID);
	}

	/// <summary>
	/// 进入聊天室
	/// </summary>
	/// <param name="roomName"></param>
	public void JoinChatroom(string roomName)
	{
		RoomNow = roomName;
		IMAPI.Instance().JoinChatRoom(roomName);
	}
	/// <summary>
	/// 离开聊天室
	/// </summary>
	public void LeaveChatroom()
	{
		IMAPI.Instance().LeaveChatRoom(RoomNow);
	}
	/// <summary>
	/// 发送聊天室消息
	/// </summary>
	/// <param name="roomName"></param>
	public void SendRoomMessage(string tex)
	{
		//和谐
		//tex = IMAPI.GetFilterText(tex);
		


		ulong questId = (ulong)DateTime.Now.ToBinary();
		YimMessage msg = new YimMessage();
		string userid = LocalInfoMgr.Info.UserID.ToString() + "_" + NetMgr.GlogFields[NetMgr.GLOG_SCHANNEL].Invoke();
		msg.sender = userid;
		msg.textContent = tex;
		msg.reciver = RoomNow;
		msg.chatType = ChatType.RoomChat;
		IMAPI.Instance().SendTextMessage(msg.reciver, msg.chatType, msg.textContent, ref questId);
		msg.id = questId;

		if (MessageCahceList.ContainsKey(msg.id))
		{
			MessageCahceList.Remove(msg.id);
		}
		MessageCahceList.Add(msg.id, msg);
		ShowMsg(msg);

		//信息转菊花
		if(msg.citem!=null)
			msg.citem.SetState(0);
	}


	/// <summary>
	/// 发送私聊消息
	/// </summary>
	/// <param name="roomName"></param>
	public void SendPrivateMessage(string id,string tex)
	{
		//和谐
		//tex = IMAPI.GetFilterText(tex);

		ulong questId = (ulong)DateTime.Now.ToBinary();
		YimMessage msg = new YimMessage();
		string userid = LocalInfoMgr.Info.UserID.ToString() + "_" + NetMgr.GlogFields[NetMgr.GLOG_SCHANNEL].Invoke();
		msg.sender = userid;
		msg.textContent = tex;
		msg.reciver = id;
		msg.chatType = ChatType.PrivateChat;
		IMAPI.Instance().SendTextMessage(msg.reciver, msg.chatType, msg.textContent, ref questId);
		msg.id = questId;


		//自己的cancel不塞进来

		if (MessageCahceList.ContainsKey(msg.id))
		{
			MessageCahceList.Remove(msg.id);
		}
		MessageCahceList.Add(msg.id, msg);
		ShowMsg(msg);

		//信息转菊花
		if (msg.citem != null)
			msg.citem.SetState(0);
	}

	/// <summary>
	/// 发送pvp相关的消息
	/// </summary>
	/// <param name="roomName"></param>
	public void SendPvpPrivateMessage(string id, string tex)
	{
		//和谐
		//tex = IMAPI.GetFilterText(tex);

		ulong questId = (ulong)DateTime.Now.ToBinary();
		YimMessage msg = new YimMessage();
		string userid = LocalInfoMgr.Info.UserID.ToString() + "_" + NetMgr.GlogFields[NetMgr.GLOG_SCHANNEL].Invoke();
		msg.sender = userid;
		msg.textContent = tex;
		msg.reciver = id;
		msg.chatType = ChatType.PrivateChat;
		IMAPI.Instance().SendTextMessage(msg.reciver, msg.chatType, msg.textContent, ref questId);
		msg.id = questId;
	}

	/// <summary>
	/// 更新消息的发送是否成功的状态
	/// </summary>
	/// <param name="msg"></param>
	void UpdateMsg(YimMessage msg)
	{
		//信息发送成功或者失败
		if (msg.citem != null)
			msg.citem.SetState(0);

		MessageCahceList.Remove(msg.id);
	}

	/// <summary>
	/// 添加消息到UI上
	/// </summary>
	/// <param name="msg"></param>
	void ShowMsg(YimMessage msg)
	{
		//这个函数是假设用来添加消息到UI上
		ChatroomController.Instance.AddMessage(msg);
	}


	#region YIMEngine.LoginListen implementation

	public void OnLogin(YIMEngine.ErrorCode errorcode, string strYouMeID)
	{
		IMAPI.Instance().JoinChatRoom(ServerRoom);
		GB.LogError("Yim OnLogin: errorcode" + errorcode + " contact:" + strYouMeID);
		GetPrivateTalkListHistory();
	}

	public void OnLogout()
	{
		GB.LogError("Yim OnLogout");
	}

	public void OnKickOff()
	{
		GB.LogError("Yim OnKickOff");
	}

	

	#endregion

	#region YIMEngine.MessageListen implementation
	//获取消息历史纪录回调
	public void OnQueryHistoryMessage(YIMEngine.ErrorCode errorcode, string targetID, int remain, List<YIMEngine.HistoryMsg> messageList)
	{
		if (errorcode == ErrorCode.Success)
		{
			for (int i = 0; i < messageList.Count; i++)
			{
				YimMessage msg = new YimMessage();
				var message = messageList[i];

				if (message.MessageType == YIMEngine.MessageBodyType.TXT)
				{
					msg.id = message.MessageID;
					msg.sender = message.SenderID;
					msg.textContent = message.Text;
					msg.reciver = message.ReceiveID;
					msg.chatType = message.ChatType;
					msg.target = targetID;
				}
				else if (message.MessageType == YIMEngine.MessageBodyType.CustomMesssage)
				{
					msg.id = message.MessageID;
					msg.sender = message.SenderID;
					msg.textContent = message.Text;
					msg.reciver = message.ReceiveID;
					msg.chatType = message.ChatType;
					msg.target = targetID;
				}
				else if (message.MessageType == YIMEngine.MessageBodyType.Voice)
				{
					msg.id = message.MessageID;
					msg.sender = message.SenderID;
					msg.textContent = message.Text;
					msg.reciver = message.ReceiveID;
					msg.chatType = message.ChatType;
					msg.target = targetID;
				}
				ChatroomController.Instance.LoadMessage(msg);
			}
			ChatroomController.Instance.RefeshTalkName();
		}
		else
		{
			
		}
	}

	public void OnSendMessageStatus(ulong iRequestID, YIMEngine.ErrorCode errorcode, uint sendTime, bool isForbidRoom, int reasonType, ulong forbidEndTime)
	{
		YimMessage msg;
		if (MessageCahceList.TryGetValue(iRequestID, out msg))
		{
			if (errorcode == ErrorCode.Success)
			{
				msg.status = 1;
				UpdateMsg(msg);
			}
			else
			{
				msg.status = 2;
				if (errorcode == ErrorCode.ForbiddenSpeak)
				{
					//发送禁言状态检查
					IMAPI.Instance().GetForbiddenSpeakInfo();
					DateTime time = Util.ToDateTime((long)forbidEndTime);
					//PopBox.Insatnce.ShowPop(string.Format("您已被禁言。{0}将解除禁言", time));
					EBox.ShowContent(string.Format("您已被禁言。{0}将解除禁言", time),0);
					EBox.ShowB1(null,"确认");
				}
				else
				{
					UpdateMsg(msg);
				}
			}

			//用于显示
			//MessageCahceList.Remove(iRequestID);
		}
		GB.Log("OnSendMessageStatus request:" + iRequestID + "errorcode:" + errorcode);
	}


	public void OnStartSendAudioMessage(ulong iRequestID, YIMEngine.ErrorCode errorcode, string strText, string strAudioPath, int iDuration)
	{
		GB.Log("OnStopSendAudioMessage request:" + iRequestID + "errorcode:" + errorcode);
	}
	public void OnSendAudioMessageStatus(ulong iRequestID, YIMEngine.ErrorCode errorcode, string strText, string strAudioPath, int iDuration, uint sendTime, bool isForbidRoom, int reasonType, ulong forbidEndTime)
	{
		GB.Log("OnSendAudioMessageStatus request:" + iRequestID + "errorcode:" + errorcode + " text:" + strText + " path:" + strAudioPath);
		GB.Log("forbid:" + isForbidRoom + "," + reasonType + "," + forbidEndTime);
	}
	public void OnStopAudioSpeechStatus(YIMEngine.ErrorCode errorcode, ulong iRequestID, string strDownloadURL, int iDuration, int iFileSize, string strLocalPath, string strText)
	{

	}
	public void OnRecvMessage(YIMEngine.MessageInfoBase message)
	{
		GB.Log("OnRecvMessage");

		YimMessage msg=new YimMessage();

		if (message.MessageType == YIMEngine.MessageBodyType.TXT)
		{
			YIMEngine.TextMessage textMsg = (YIMEngine.TextMessage)message;
			GB.Log("OnRecvMessage text:" + textMsg.Content + " send:" + textMsg.SenderID + "recv:" + textMsg.RecvID);

			msg.id = textMsg.RequestID;
			msg.sender = textMsg.SenderID;
			msg.textContent = textMsg.Content;
			msg.reciver = textMsg.RecvID;
			msg.chatType = textMsg.ChatType;

			

		}
		else if (message.MessageType == YIMEngine.MessageBodyType.CustomMesssage)
		{
			YIMEngine.CustomMessage customMsg = (YIMEngine.CustomMessage)message;
			GB.Log("OnRecvMessage custom:" + System.Convert.ToBase64String(customMsg.Content) + " send:" + customMsg.SenderID + "recv:" + customMsg.RecvID);

			msg.id = customMsg.RequestID;
			msg.sender = customMsg.SenderID;
			msg.textContent = System.Convert.ToBase64String(customMsg.Content);
			msg.reciver = customMsg.RecvID;
			msg.chatType = customMsg.ChatType; 

		}
		else if (message.MessageType == YIMEngine.MessageBodyType.Voice)
		{
			YIMEngine.VoiceMessage voiceMsg = (YIMEngine.VoiceMessage)message;
			GB.Log("OnRecvMessage voice:" + voiceMsg.Text + " send:" + voiceMsg.SenderID + "recv:" + voiceMsg.RecvID);
			YIMEngine.IMAPI.Instance().DownloadAudioFile(voiceMsg.RequestID, "/sdcard/abc.wav");

			msg.id = message.RequestID;
			msg.sender = voiceMsg.SenderID;
			msg.textContent = voiceMsg.Text;
			msg.reciver = voiceMsg.RecvID;
			msg.chatType = voiceMsg.ChatType;
		}
		ShowMsg(msg);
	}
	public void OnRecvNewMessage(YIMEngine.ChatType chatType, string targetID)
	{
		GB.LogError("OnRecvNewMessage");
	}
	public void OnTranslateTextComplete(YIMEngine.ErrorCode errorcode, uint requestID, string text, YIMEngine.LanguageCode destLangCode)
	{

	}

	public void OnGetForbiddenSpeakInfo(YIMEngine.ErrorCode errorcode, List<YIMEngine.ForbiddenSpeakInfo> forbiddenSpeakList)
	{
		GB.Log("OnGetForbiddenSpeakInfo:" + errorcode + "," + forbiddenSpeakList.Count);
		for (int i = 0; i < forbiddenSpeakList.Count; i++)
		{
			YIMEngine.ForbiddenSpeakInfo info = forbiddenSpeakList[i];
			Debug.Log("jinyan:" + info.ChannelID + "," + info.IsForbidRoom + "," + info.ReasonType + "," + info.EndTime);

			if (info.IsForbidRoom && RoomNow == info.ChannelID)
			{
				DateTime time = Util.ToDateTime((long)info.EndTime);
				PopBox.Insatnce.ShowPop(string.Format("该频道被禁言。{0}将解除禁言", time));
			}
		}
	}
	public void OnAccusationResultNotify(YIMEngine.AccusationDealResult result, string userID, uint accusationTime)
	{
	}

	public void OnGetRecognizeSpeechText(ulong iRequestID, YIMEngine.ErrorCode errorcode, string text)
	{

	}

	public void OnBlockUser(YIMEngine.ErrorCode errorcode, string userID, bool block)
	{

	}

	public void OnUnBlockAllUser(YIMEngine.ErrorCode errorcode)
	{

	}

	public void OnGetBlockUsers(YIMEngine.ErrorCode errorcode, List<string> userList)
	{

	}

	public void OnRecordVolumeChange(float volume)
	{

	}

	public void OnQueryRoomHistoryMessageFromServer(YIMEngine.ErrorCode errorcode, string roomID, int remain, List<YIMEngine.MessageInfoBase> messageList)
	{
		if (errorcode == ErrorCode.Success)
		{
			for (int i = 0; i < messageList.Count; i++)
			{
				YimMessage msg = new YimMessage();
				var message = messageList[i];
				YIMEngine.TextMessage textMsg = (YIMEngine.TextMessage)message;
				if (message.MessageType == YIMEngine.MessageBodyType.TXT)
				{
					msg.id = textMsg.RequestID;
					msg.sender = textMsg.SenderID;
					msg.textContent = textMsg.Content;
					msg.reciver = textMsg.RecvID;
					msg.chatType = textMsg.ChatType;
				}
				else if (message.MessageType == YIMEngine.MessageBodyType.CustomMesssage)
				{
					msg.id = textMsg.RequestID;
					msg.sender = textMsg.SenderID;
					msg.textContent = textMsg.Content;
					msg.reciver = textMsg.RecvID;
					msg.chatType = textMsg.ChatType;
				}
				else if (message.MessageType == YIMEngine.MessageBodyType.Voice)
				{
					msg.id = textMsg.RequestID;
					msg.sender = textMsg.SenderID;
					msg.textContent = textMsg.Content;
					msg.reciver = textMsg.RecvID;
					msg.chatType = textMsg.ChatType;
				}
				ChatroomController.Instance.LoadRoomMessage(msg);
			}
			//ChatroomController.Instance.RefeshTalkRoom();
		}
		else
		{

		}
	}

	#endregion

	#region YIMEngine.ChatRoomListen implementation

	public void OnJoinRoom(YIMEngine.ErrorCode errorcode, string strChatRoomID)
	{
		GB.Log("加入房间 errorcode:" + errorcode + " strChatRoomID:" + strChatRoomID);
	}
	public void OnLeaveRoom(YIMEngine.ErrorCode errorcode, string strChatRoomID)
	{
	}
	public void OnLeaveAllRooms(YIMEngine.ErrorCode errorcode)
	{
		GB.Log("离开所有房间 errorcode:" + errorcode);
	}
	public void OnUserJoinChatRoom(string strRoomID, string strUserID)
	{
	}
	public void OnUserLeaveChatRoom(string strRoomID, string strUserID)
	{
	}
	public void OnGetRoomMemberCount(YIMEngine.ErrorCode errorcode, string strRoomID, uint count)
	{
	}


	#endregion

	#region YIMEngine.AudioPlayListen implementation

	public void OnPlayCompletion(YIMEngine.ErrorCode errorcode, string path)
	{
		GB.Log("play audio done errorcode:" + errorcode);
	}
	public void OnGetMicrophoneStatus(YIMEngine.AudioDeviceStatus status)
	{

	}
	#endregion

	#region YIMEngine.ContactListen implementation

	public void OnGetContact(List<YIMEngine.ContactsSessionInfo> contactLists)
	{
		for (int i = 0; i < contactLists.Count; i++)
		{
			GetPrivateTalkHistory(contactLists[i].ContactID);
		}
	}

	public void OnGetUserInfo(YIMEngine.ErrorCode code, string userID, YIMEngine.IMUserInfo userInfo)
	{
		GB.Log("OnGetUserInfo code:" + code + " userInfo: " + userInfo.ToJsonString());
	}

	public void OnQueryUserStatus(YIMEngine.ErrorCode code, string userID, YIMEngine.UserStatus status)
	{
		GB.Log("OnQueryUserStatus code:" + code + " userID: " + userID + " status:" + status);
	}

	#endregion


	#region YIMEngine.LocationListen implementation

	public void OnUpdateLocation(YIMEngine.ErrorCode errorcode, YIMEngine.GeographyLocation location)
	{

	}

	public void OnGetNearbyObjects(YIMEngine.ErrorCode errorcode, List<YIMEngine.RelativeLocation> neighbourList, uint startDistance, uint endDistance)
	{

	}

	public void OnGetDistance(YIMEngine.ErrorCode errorcode, string userID, uint distance)
	{

	}

	#endregion

	#region YIMEngine.DownloadListen implementation
	public void OnDownload(YIMEngine.ErrorCode errorcode, YIMEngine.MessageInfoBase message, string strSavePath)
	{
		GB.Log("下载完成，errorcode=" + errorcode + " type: " + message.MessageType + " 保存路径:" + strSavePath);
		YIMEngine.IMAPI.Instance().StartPlayAudio(strSavePath);
	}

	public void OnDownloadByUrl(YIMEngine.ErrorCode errorcode, string strFromUrl, string strSavePath)
	{

	}

	#endregion

	#region YIMEngine.ReconnectListen implementation

	public void OnStartReconnect()
	{

	}

	public void OnRecvReconnectResult(YIMEngine.ReconnectResult result)
	{

	}

	#endregion

	#region YIMEngine.NoticeListen implementation
	public void OnRecvNotice(YIMEngine.Notice notice)
	{
	}
	public void OnCancelNotice(ulong noticeID, string channelID)
	{
	}

	#endregion

	void OnApplicationQuit()
	{
		GB.LogError("Quit");
#if UNITY_EDITOR
		IMAPI.Instance().Logout();
#endif
	}

 */
public class YIM : MonoBehaviour
{


	public static YIM Instance { get; private set; }

	//当前房间ID
	private string RoomNow;

	//服务器房间ID
	public string ServerRoom="Server";



	// Use this for initialization
	void Awake ()
	{
		Instance = this;

		DontDestroyOnLoad(gameObject);
	}

	public static string Hexie(string t)
	{
		string targetWord = t;
		string outputWord = "";
		

		return outputWord;
	}

	/// <summary>
	/// 初始化盛大屏蔽字
	/// </summary>
	public void InitSdPinbizi()
	{

	}

	/// <summary>
	/// 登录
	/// </summary>
	public void Login()
	{
		
	}
	/// <summary>
	/// 登出
	/// </summary>
	public void Logout()
	{
		
	}

	/// <summary>
	/// 获取最近联系人
	/// </summary>
	public void GetPrivateTalkListHistory()
	{
	
	}
	/// <summary>
	/// 获取某人历史记录
	/// </summary>
	public void GetPrivateTalkHistory(string friendId)
	{
		
	}

	/// <summary>
	/// 获取房间历史记录
	/// </summary>
	public void GetRoomTalkHistory(string roomId)
	{

	}

	/// <summary>
	/// 清除某人历史记录
	/// </summary>
	public void DelPrivateTalkHistory(string friendId)
	{
	}

	/// <summary>
	/// 清除某条聊天记录
	/// </summary>
	public void DelPrivateTalkId(ulong messageID)
	{
	}

	/// <summary>
	/// 进入聊天室
	/// </summary>
	/// <param name="roomName"></param>
	public void JoinChatroom(string roomName)
	{
	}
	/// <summary>
	/// 离开聊天室
	/// </summary>
	public void LeaveChatroom()
	{
	}
	/// <summary>
	/// 发送聊天室消息
	/// </summary>
	/// <param name="roomName"></param>
	public void SendRoomMessage(string tex)
	{
	}


	/// <summary>
	/// 发送私聊消息
	/// </summary>
	/// <param name="roomName"></param>
	public void SendPrivateMessage(string id,string tex)
	{
	}

	/// <summary>
	/// 发送pvp相关的消息
	/// </summary>
	/// <param name="roomName"></param>
	public void SendPvpPrivateMessage(string id, string tex)
	{
	}




}
