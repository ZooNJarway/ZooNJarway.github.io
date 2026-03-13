# 文件上传漏洞

> 文件上传漏洞是一种常见的Web安全漏洞，攻击者可以通过上传恶意文件（如脚本文件、恶意软件等）到服务器，从而执行任意代码或获取敏感信息。

> 木马选择(详见信息收集)
>
> ====如何区别对方服务器是windows还是linux====
>
> 在导航栏里修改url的大小写：如果修改后能访问=>Windows，不能访问=>linux
>
> ====挂什么马====（站点用什么代码搭建挂什么马）
>
> 1.看扩展名：找post包提交的页面，可能会看到扩展名
>
> 2.看中间件：
>
> ​	Apache通常搭建php站点
>
> ​	IIS通常搭建asp，aspx站点
>
> ​	tomcat,jboss,weblogic通常搭建jsp站点
>
> 3.f12检查页面，找找有没有扩展名

## 一.文件上传漏洞介绍

### （1）upload产生的原因：

#### ·缺乏文件类型验证：

> 服务器没有对上传的文件类型进行严格的验证，允许上传任意类型的文件。
> 例如，只检查文件扩展名而不检查文件内容，攻击者可以通过修改文件扩展名绕过验证。

#### ·不安全的文件存储路径：

> 上传的文件被存储在Web可访问的目录中，攻击者可以直接访问并执行这些文件。
> 例如，将上传的文件存储在Web根目录下，攻击者可以通过URL直接访问并执行这些文件。

#### ·缺乏文件内容检测：

> 服务器没有对上传文件的内容进行检测，攻击者可以上传包含恶意代码的文件。
> 例如，上传一个看似图片的文件，但实际上包含PHP代码。

#### ·权限管理不当：

> 上传的文件具有可执行权限，攻击者可以利用这一点执行恶意代码。
> 例如，上传的文件被设置为可执行，攻击者可以通过访问该文件执行任意命令。

### （2）如何挖掘upload漏洞：

> 看到可以上传文件的地方，就可能存在upload漏洞（例如上传头像，副本）

### (3)文件上传漏洞前提：

> 1.魔术符号要关闭，2.php版本小于5.4,5.3

## 二.绕过方法

![1731848821089](images/1731848821089.png)

![1731848857931](images/1731848857931.png)

## （1）客户端绕过

***`Pass-1`***

> 通常情况下，前端JavaScript会对上传的文件的扩展名做过滤，这种情况很简单，只需要通过bp抓包修改扩展名即可~

> 例如：前端只允许上传.jpg .png .gif格式的文件

```javascript
function checkFile() {
    var file = document.getElementsByName('upload_file')[0].value; // 获取文件输入框的值
    if (file == null || file == "") { // 检查是否选择了文件
        alert("请选择要上传的文件!"); // 提示用户选择文件
        return false; // 返回false，阻止表单提交
    }
    // 定义允许上传的文件类型
    var allow_ext = ".jpg|.png|.gif";
    // 提取上传文件的类型
    var ext_name = file.substring(file.lastIndexOf(".")); // 获取文件扩展名
    // 判断上传文件类型是否允许上传
    if (allow_ext.indexOf(ext_name + "|") == -1) { // 检查文件扩展名是否在允许的扩展名列表中
        var errMsg = "该文件不允许上传，请上传" + allow_ext + "类型的文件,当前文件类型为：" + ext_name; // 构建错误提示信息
        alert(errMsg); // 提示用户错误信息
        return false; // 返回false，阻止表单提交
    }
}
```

> php后端代码

```php
#Pass-1
function checkFile() {
    var file = document.getElementsByName('upload_file')[0].value;
    if (file == null || file == "") {
        alert("请选择要上传的文件!");
        return false;
    }
    //定义允许上传的文件类型
    var allow_ext = ".jpg|.png|.gif";
    //提取上传文件的类型
    var ext_name = file.substring(file.lastIndexOf("."));
    //判断上传文件类型是否允许上传
    if (allow_ext.indexOf(ext_name + "|") == -1) {
        var errMsg = "该文件不允许上传，请上传" + allow_ext + "类型的文件,当前文件类型为：" + ext_name;
        alert(errMsg);
        return false;
    }
}
```

> 选择要上传的木马文件，由于前端过滤，所有把扩展名改为jpg格式

![1731850002135](images/1731850002135.png)

> 打开bp拦截，上传文件，请求包被拦截，可以看到上传的文件：

![1731850229996](images/1731850229996.png)

> 将扩展名修改为.php后，放包

![1731850361663](images/1731850361663.png)

> 可以看到，木马已经成功上传了

![1731850458950](images/1731850458950.png)

> 复制图片链接，访问一下

![1731850504016](images/1731850504016.png)

> 成功

## （2）服务器绕过

### <1>基于后缀绕过

#### *黑名单绕过

##### 上传特殊可解析后缀

***`pass-3`***

> 后端源代码

```php
$is_upload = false;
$msg = null;
if (isset($_POST['submit'])) {
    if (file_exists(UPLOAD_PATH)) {
        $deny_ext = array('.asp','.aspx','.php','.jsp');
        $file_name = trim($_FILES['upload_file']['name']);
        $file_name = deldot($file_name);//删除文件名末尾的点
        $file_ext = strrchr($file_name, '.');
        $file_ext = strtolower($file_ext); //转换为小写
        $file_ext = str_ireplace('::$DATA', '', $file_ext);//去除字符串::$DATA
        $file_ext = trim($file_ext); //收尾去空

        if(!in_array($file_ext, $deny_ext)) {
            $temp_file = $_FILES['upload_file']['tmp_name'];
            $img_path = UPLOAD_PATH.'/'.date("YmdHis").rand(1000,9999).$file_ext;            
            if (move_uploaded_file($temp_file,$img_path)) {
                 $is_upload = true;
            } else {
                $msg = '上传出错！';
            }
        } else {
            $msg = '不允许上传.asp,.aspx,.php,.jsp后缀文件！';
        }
    } else {
        $msg = UPLOAD_PATH . '文件夹不存在,请手工创建！';
    }
}
```

> 这里是黑名单验证(‘.asp‘,‘.aspx‘,‘.php‘,‘.jsp‘)，我们可上传php3,php5...等这样可以被服务器解析的后缀名

![1731851025251](images/1731851025251.png)

> 放包后，可以看到木马上传成功

![1731851138350](images/1731851138350.png)

> 成功

##### 上传.htaccess

**`pass-4`**

![1731851350149](images/1731851350149.png)

> 意思是上传到这个目录的任意文件任意文件都会当作php文件来解析

![1731851336816](images/1731851336816.png)



> 后端源代码

```php
$is_upload = false;
$msg = null;
if (isset($_POST['submit'])) {
    if (file_exists(UPLOAD_PATH)) {
        $deny_ext = array(".php",".php5",".php4",".php3",".php2","php1",".html",".htm",".phtml",".pht",".pHp",".pHp5",".pHp4",".pHp3",".pHp2","pHp1",".Html",".Htm",".pHtml",".jsp",".jspa",".jspx",".jsw",".jsv",".jspf",".jtml",".jSp",".jSpx",".jSpa",".jSw",".jSv",".jSpf",".jHtml",".asp",".aspx",".asa",".asax",".ascx",".ashx",".asmx",".cer",".aSp",".aSpx",".aSa",".aSax",".aScx",".aShx",".aSmx",".cEr",".sWf",".swf");
        $file_name = trim($_FILES['upload_file']['name']);
        $file_name = deldot($file_name);//删除文件名末尾的点
        $file_ext = strrchr($file_name, '.');
        $file_ext = strtolower($file_ext); //转换为小写
        $file_ext = str_ireplace('::$DATA', '', $file_ext);//去除字符串::$DATA
        $file_ext = trim($file_ext); //收尾去空

        if (!in_array($file_ext, $deny_ext)) {
            $temp_file = $_FILES['upload_file']['tmp_name'];
            $img_path = UPLOAD_PATH.'/'.$file_name;
            if (move_uploaded_file($temp_file, $img_path)) {
                $is_upload = true;
            } else {
                $msg = '上传出错！';
            }
        } else {
            $msg = '此文件不允许上传!';
        }
    } else {
        $msg = UPLOAD_PATH . '文件夹不存在,请手工创建！';
    }
}
```

> 分析代码发现，这里对上传的后缀名的判断增加了，php3.php5....已经不允许上传，但是没有限制.htaccess文件的上传，所以我们依然可以使用

> 上传这个htaccess文件

![1731851584765](images/1731851584765.png)

> 上传成功

![1731851649850](images/1731851649850.png)

> 现在我们上传一个.jpg格式的木马进去，复制图片链接然后访问，发现jpg木马当作php解析了

![1731851952613](images/1731851952613.png)

![1731852003788](images/1731852003788.png)

> 这个webshell还挺酷炫

##### ·利用操作系统特性(Win)

**`pass-4`**

> 众所周知，Windows系统的文件扩展名不允许出现":"冒号，我们可以利用这个特性来上传木马文件

![1731852234969](images/1731852234969.png)

> 老规矩，抓包，改名~

![1731852322193](images/1731852322193.png)

> 扩展名改成:.jpg后，上传到服务器，windows系统发现扩展名里有":"会直接把：后面的内容删除，这样就剩下php

> 进入我们的服务器看一下，发现文件大小是0kb，说明文件进来了，但是没有内容

![1731852510956](images/1731852510956.png)

> 解决方案也很简单，再次上传同一个木马文件，这次把后缀名改为`fuck.<`或`fuck.<<<`或`fuck.>>>`或`fuck.>><`后再次上传，重写`fuck.php`文件内容，Webshell代码就会写入原来的`fuck.php`空文件中。

![1731852837167](images/1731852837167.png)

> 现在进服务器看看，哎~有了

![1731852887363](images/1731852887363.png)

> 访问这个fuck文件

![1731853054110](images/1731853054110.png)

> fuck进去了（木马网上找的，密码用文本编辑器打开就能找到，懒得找了:>）

==================================================================================

##### 空格，点绕过(Win)

> 众所周知，Windows系统的扩展名不允许出现"."和空格，同理，我们可以在扩展名后加.和空格来绕过

**`pass-6-7-9`**(利用好特性，看着加点和空格就行)

![1731855264242](images/1731855264242.png)

> 访问一下，进去了~

![1731855324142](images/1731855324142.png)

##### **后缀大小写绕过**

**`pass-5`**

> 后端源代码

```php
$is_upload = false;
$msg = null;
if (isset($_POST['submit'])) {
    if (file_exists(UPLOAD_PATH)) {
        $deny_ext = array(".php",".php5",".php4",".php3",".php2",".html",".htm",".phtml",".pht",".pHp",".pHp5",".pHp4",".pHp3",".pHp2",".Html",".Htm",".pHtml",".jsp",".jspa",".jspx",".jsw",".jsv",".jspf",".jtml",".jSp",".jSpx",".jSpa",".jSw",".jSv",".jSpf",".jHtml",".asp",".aspx",".asa",".asax",".ascx",".ashx",".asmx",".cer",".aSp",".aSpx",".aSa",".aSax",".aScx",".aShx",".aSmx",".cEr",".sWf",".swf",".htaccess");
        $file_name = trim($_FILES['upload_file']['name']);
        $file_name = deldot($file_name);//删除文件名末尾的点
        $file_ext = strrchr($file_name, '.');
        $file_ext = str_ireplace('::$DATA', '', $file_ext);//去除字符串::$DATA
        $file_ext = trim($file_ext); //首尾去空

        if (!in_array($file_ext, $deny_ext)) {
            $temp_file = $_FILES['upload_file']['tmp_name'];
            $img_path = UPLOAD_PATH.'/'.date("YmdHis").rand(1000,9999).$file_ext;
            if (move_uploaded_file($temp_file, $img_path)) {
                $is_upload = true;
            } else {
                $msg = '上传出错！';
            }
        } else {
            $msg = '此文件类型不允许上传！';
        }
    } else {
        $msg = UPLOAD_PATH . '文件夹不存在,请手工创建！';
    }
}
```

> 分析代码，发现以.htaccess为后缀的文件已经不允许上传，但是  $file_ext = strtolower($file_ext); //转换为小写  这一句没有了，我们就可以使用文件名后缀大小写混合绕过，把1.php改为1.phP...来上传

![1731853875184](images/1731853875184.png)

> 传进去了

![1731853923207](images/1731853923207.png)

> 访问一下

![1731854589585](images/1731854589585.png)

> 进去了

##### "::data"绕过(Win)

**`pass-8`**

> 源代码

```php
$is_upload = false;
$msg = null;
if (isset($_POST['submit'])) {
    if (file_exists(UPLOAD_PATH)) {
        $deny_ext = array(".php",".php5",".php4",".php3",".php2",".html",".htm",".phtml",".pht",".pHp",".pHp5",".pHp4",".pHp3",".pHp2",".Html",".Htm",".pHtml",".jsp",".jspa",".jspx",".jsw",".jsv",".jspf",".jtml",".jSp",".jSpx",".jSpa",".jSw",".jSv",".jSpf",".jHtml",".asp",".aspx",".asa",".asax",".ascx",".ashx",".asmx",".cer",".aSp",".aSpx",".aSa",".aSax",".aScx",".aShx",".aSmx",".cEr",".sWf",".swf",".htaccess");
        $file_name = trim($_FILES['upload_file']['name']);
        $file_name = deldot($file_name);//删除文件名末尾的点
        $file_ext = strrchr($file_name, '.');
        $file_ext = strtolower($file_ext); //转换为小写
        $file_ext = trim($file_ext); //首尾去空
        
        if (!in_array($file_ext, $deny_ext)) {
            $temp_file = $_FILES['upload_file']['tmp_name'];
            $img_path = UPLOAD_PATH.'/'.date("YmdHis").rand(1000,9999).$file_ext;
            if (move_uploaded_file($temp_file, $img_path)) {
                $is_upload = true;
            } else {
                $msg = '上传出错！';
            }
        } else {
            $msg = '此文件类型不允许上传！';
        }
    } else {
        $msg = UPLOAD_PATH . '文件夹不存在,请手工创建！';
    }
}
```

> 分析代码，少了    $file_ext = str_ireplace(‘::$DATA‘, ‘‘, $file_ext);//去除字符串::$DATA    这一句，我们可以采用Windows文件流特性绕过，文件名改成1.php::$DATA , 上传成功后保存的文件名其实是1.php

![1731938588539](images/1731938588539.png)

##### 双后缀绕过

**`pass-10`**

> 源代码

```php
$is_upload = false;
$msg = null;
if (isset($_POST['submit'])) {
    if (file_exists(UPLOAD_PATH)) {
        $deny_ext = array("php","php5","php4","php3","php2","html","htm","phtml","pht","jsp","jspa","jspx","jsw","jsv","jspf","jtml","asp","aspx","asa","asax","ascx","ashx","asmx","cer","swf","htaccess");

        $file_name = trim($_FILES['upload_file']['name']);
        $file_name = str_ireplace($deny_ext,"", $file_name);
        $temp_file = $_FILES['upload_file']['tmp_name'];
        $img_path = UPLOAD_PATH.'/'.$file_name;        
        if (move_uploaded_file($temp_file, $img_path)) {
            $is_upload = true;
        } else {
            $msg = '上传出错！';
        }
    } else {
        $msg = UPLOAD_PATH . '文件夹不存在,请手工创建！';
    }
}
```

> 分析代码，由于 $file_name = str_ireplace($deny_ext,"", $file_name);   只对文件后缀名进行一次过滤，这样的话，双写文件名绕过，文件名改成1.pphphp

![1731939160075](images/1731939160075.png)

#### *白名单绕过（重点）

##### MIME绕过

**`pass-2`**

> 源代码

```php
$is_upload = false;
$msg = null;
if (isset($_POST['submit'])) {
    if (file_exists(UPLOAD_PATH)) {
        if (($_FILES['upload_file']['type'] == 'image/jpeg') || ($_FILES['upload_file']['type'] == 'image/png') || ($_FILES['upload_file']['type'] == 'image/gif')) {
            $temp_file = $_FILES['upload_file']['tmp_name'];
            $img_path = UPLOAD_PATH . '/' . $_FILES['upload_file']['name']            
            if (move_uploaded_file($temp_file, $img_path)) {
                $is_upload = true;
            } else {
                $msg = '上传出错！';
            }
        } else {
            $msg = '文件类型不正确，请重新上传！';
        }
    } else {
        $msg = UPLOAD_PATH.'文件夹不存在,请手工创建！';
    }
}
```

> 由代码可知，对文件MIME类型进行了验证判断

```bash
#常见的MIME类型(通用型)：
超文本标记语言文本.html==> text/html
xml文档 .xml==> text/xml
XHTML文档 .xhtml==> application/xhtml+xml
普通文本 .txt==> text/plain
RTF文本 .rtf==> application/rtf
PDF文档 .pdf==> application/pdf
Microsoft Word文件 .word==> application/msword
PNG图像 .png==> image/png
GIF图形 .gif==> image/gif
JPEG图形 .jpeg,.jpg==>image/jpeg
au声音文件 .au==> audio/basic
MIDI音乐文件 mid,.midi==> audio/midi,audio/x-midi
RealAudio音乐文件 .ra, .ram==> audio/x-pn-realaudio
MPEG文件 .mpg,.mpeg==> video/mpeg
AVI文件 .avi==> video/x-msvideo
GZIP文件 .gz==> application/x-gzip
TAR文件 .tar==> application/x-tar
任意的二进制数据 application/octet-stream
```

> 截断上传数据包，修改Content-Type为**image/gif**，然后放行数据包，代码只判断了MIME类型，类型符合源码即可，不用管文件扩展名

![1731939744515](images/1731939744515.png)

##### %00,0x00,oxoa截断（重点）

**`pass-11`**

> 源代码

```php
$is_upload = false;
$msg = null;
if(isset($_POST['submit'])){
    $ext_arr = array('jpg','png','gif');
    $file_ext = substr($_FILES['upload_file']['name'],strrpos($_FILES['upload_file']['name'],".")+1);
    if(in_array($file_ext,$ext_arr)){
        $temp_file = $_FILES['upload_file']['tmp_name'];
        $img_path = $_GET['save_path']."/".rand(10, 99).date("YmdHis").".".$file_ext;

        if(move_uploaded_file($temp_file,$img_path)){
            $is_upload = true;
        } else {
            $msg = '上传出错！';
        }
    } else{
        $msg = "只允许上传.jpg|.png|.gif类型文件！";
    }
}
```

> 分析代码，这是以时间戳的方式对上传文件进行命名，使用上传路径名%00截断绕过，不过这需要对文件有足够的权限，比如说创建文件夹，上传的文件名写成1.jpg, save_path改成../upload/1.php%00
> (1.php%00.jpg经过**url****转码**后会变为1.php\000.jpg)，最后保存下来的文件就是1.php

![1731940167283](images/1731940167283.png)

**`pass-12`**

> 源代码

```php
$is_upload = false;
$msg = null;
if(isset($_POST['submit'])){
    $ext_arr = array('jpg','png','gif');
    $file_ext = substr($_FILES['upload_file']['name'],strrpos($_FILES['upload_file']['name'],".")+1);
    if(in_array($file_ext,$ext_arr)){
        $temp_file = $_FILES['upload_file']['tmp_name'];
        $img_path = $_POST['save_path']."/".rand(10, 99).date("YmdHis").".".$file_ext;

        if(move_uploaded_file($temp_file,$img_path)){
            $is_upload = true;
        } else {
            $msg = "上传失败";
        }
    } else {
        $msg = "只允许上传.jpg|.png|.gif类型文件！";
    }
}
```

> 原理同**Pass-11**，上传路径0x00绕过。利用Burpsuite的Hex功能将save_path改成../upload/1.php【二进制00】形式

![1731940398110](images/1731940398110.png)

![1731940534546](images/1731940534546.png)

![1731940444996](images/1731940444996.png)

![1731940496305](images/1731940496305.png)

### <2>内容检查绕过

##### 文件头绕过

**`pass-13`**

> 源代码

```php
function getReailFileType($filename){
    $file = fopen($filename, "rb");
    $bin = fread($file, 2); //只读2字节
    fclose($file);
    $strInfo = @unpack("C2chars", $bin);    
    $typeCode = intval($strInfo['chars1'].$strInfo['chars2']);    
    $fileType = '';    
    switch($typeCode){      
        case 255216:            
            $fileType = 'jpg';
            break;
        case 13780:            
            $fileType = 'png';
            break;        
        case 7173:            
            $fileType = 'gif';
            break;
        default:            
            $fileType = 'unknown';
        }    
        return $fileType;
}

$is_upload = false;
$msg = null;
if(isset($_POST['submit'])){
    $temp_file = $_FILES['upload_file']['tmp_name'];
    $file_type = getReailFileType($temp_file);

    if($file_type == 'unknown'){
        $msg = "文件未知，上传失败！";
    }else{
        $img_path = UPLOAD_PATH."/".rand(10, 99).date("YmdHis").".".$file_type;
        if(move_uploaded_file($temp_file,$img_path)){
            $is_upload = true;
        } else {
            $msg = "上传出错！";
        }
    }
}
```

> 绕过文件头检查，添加GIF图片的文件头GIF89a，绕过GIF图片检查。

![1731941054892](images/1731941054892.png)

![1731941070907](images/1731941070907.png)

> 写一句话木马，配合中国菜刀使用

![1731942324944](images/1731942324944.png)

> 配合文件包含漏洞

![1731942534591](images/1731942534591.png)

![1731942645027](images/1731942645027.png)

![1731942609352](images/1731942609352.png)

![1731942717388](images/1731942717388.png)

![1731943128544](images/1731943128544.png)

> 或者我们使用命令copy 1.jpg /b + shell.php /a
> webshell.jpg，将php一句话追加到jpg图片末尾，代码不全的话，人工补充完整。形成一个包含Webshell代码的新jpg图片，然后直接上传即可。但是我们没有办法拿到shell，应为我们上传的图片马无法被解析成php形式，通常图片马配合%00或者0x00截断上传，或者配合解析漏洞

![1731943186284](images/1731943186284.png)

> 建议利用这个工具：把图片扔进去，会在图片随机位置插入一句话木马

##### 突破getimagesize()

**`pass-14`**

> 源码

```php
function isImage($filename){
    $types = '.jpeg|.png|.gif';
    if(file_exists($filename)){
        $info = getimagesize($filename);
        $ext = image_type_to_extension($info[2]);
        if(stripos($types,$ext)>=0){
            return $ext;
        }else{
            return false;
        }
    }else{
        return false;
    }
}

$is_upload = false;
$msg = null;
if(isset($_POST['submit'])){
    $temp_file = $_FILES['upload_file']['tmp_name'];
    $res = isImage($temp_file);
    if(!$res){
        $msg = "文件未知，上传失败！";
    }else{
        $img_path = UPLOAD_PATH."/".rand(10, 99).date("YmdHis").$res;
        if(move_uploaded_file($temp_file,$img_path)){
            $is_upload = true;
        } else {
            $msg = "上传出错！";
        }
    }
}
```

> getimagesize() 函数用于获取图像尺寸 ，索引 2 给出的是图像的类型，返回的是数字，其中1 = GIF，2 = JPG，3 = PNG，4 = SWF，5 = PSD，6 = BMP，7 = TIFF(intel byte order)，8 = TIFF(motorola byte order)，9 = JPC，10 = JP2，11 = JPX，12 = JB2，13 = SWC，14 = IFF，15 = WBMP，16 = XBM
>
> 这里有详解：https://blog.csdn.net/sanbingyutuoniao123/article/details/52166617
>
> image_type_to_extension() 函数用于获取图片后缀

