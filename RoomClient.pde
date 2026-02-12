import oscP5.*;
import netP5.*;
/**
  Add this to the main file
  void oscEvent(OscMessage msg) {
   rc.handleOscMessage(msg);
  }
*/
class RoomClient {
  private OscP5 oscP5;
  private NetAddress server;
  public boolean use_random_id_suffix = false;
  private int random_id_suffix = -1;
  public float myValue;
  public int myShutdownValue =-1;
  private int roomShutdown = 0;
  public boolean getRoomShutdown() {
    return roomShutdown ==1;
  }
  private int myPort;
  public String serverIp;
  public int serverPort;

  String clientName = "NONE";

  private float combinedValue = 0;
  RoomClient(String name) {
    clientName = name;
    random_id_suffix = round(random(0, 100));
  }
  public float getCombinedValue() {
    return combinedValue;
  }
  public void handleOscMessage(OscMessage msg) {
    String endpoint = msg.addrPattern();
    String[] parts = endpoint.split("/");
    if (parts.length==1) {
      println("Ignoring address because too small " + endpoint);
      return;
    }
    // Ignore dumbass values like /_samplerate
    // I couldn't figure that shit out
    if (parts[1].charAt(0) =='_') {
      println("Ignoring address because _ " + endpoint);
      return;
    }
    // println(parts[1]);
    if (!parts[1].equals("room")) {
      println("Ignoring non room pattern " + endpoint);
      return;
    }
    if (parts.length<3) {
      println("Ignoring pattern room/<nothing>");
      return;
    }

    if (parts[2].equals("value")) {
      if (msg.arguments().length > 0) {
        char type = msg.typetag().charAt(0);  // first value's type
        float value = 0;
        if (type == 'f') {
          value= msg.get(0).floatValue();
          // println("Port: " + port);
          combinedValue = value;
        } else {
          println("Value value is not a float. Type: " + type);
        }
      }
    }

    if (parts[2].equals("shutdown")) {
      if (msg.arguments().length > 0) {
        char type = msg.typetag().charAt(0);  // first value's type
        int value = 0;
        if (type == 'i') {
          value= msg.get(0).intValue();
          if (value!=-1) {
            roomShutdown = value;
          }
        } else {
          println("Shutdown value is not an int. Type: " + type);
        }
      }
    }
  }
  public void setup(PApplet pApp, int _myPort, String _serverIp, int _serverPort) {
    myPort = _myPort;
    serverIp = _serverIp;
    serverPort = _serverPort;
    oscP5 = new OscP5(pApp, myPort);
    server = new NetAddress(serverIp, serverPort);
  }
  public String getName() {
    return clientName + (use_random_id_suffix?"-"+random_id_suffix : "");
  }
  void sendPort() {
    OscMessage msg = new OscMessage("/room/" + getName() + "/port");
    msg.add(oscP5.properties().listeningPort());
    oscP5.send(msg, server);
  }
  void sendValue() {
    OscMessage msg = new OscMessage("/room/" + getName() + "/value");
    msg.add(myValue);
    oscP5.send(msg, server);
  }
  void sendShutdown() {
    OscMessage msg = new OscMessage("/room/" + getName() + "/shutdown");
    msg.add(myShutdownValue);
    oscP5.send(msg, server);
  }
  public void update() {
    sendPort();
    sendValue();
    if (myShutdownValue!=-1) {
      sendShutdown();
    }
  }
}
