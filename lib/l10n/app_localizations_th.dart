// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appName => 'Alacena';

  @override
  String get home => 'หน้าหลัก';

  @override
  String get pantry => 'ห้องเก็บอาหาร';

  @override
  String get shopping => 'รายการซื้อของ';

  @override
  String get dishes => 'เมนูอาหาร';

  @override
  String get settings => 'การตั้งค่า';

  @override
  String get addItem => 'เพิ่มรายการ';

  @override
  String get emptyPantry => 'ห้องเก็บอาหารของคุณว่างเปล่า';

  @override
  String get randomDish => 'สุ่มเมนูอาหาร';

  @override
  String get available => 'มีแล้ว';

  @override
  String get missing => 'ขาด';

  @override
  String get addMissing => 'เพิ่มวัตถุดิบที่ขาดลงในรายการ';

  @override
  String get theme => 'ธีม';

  @override
  String get language => 'ภาษา';

  @override
  String get system => 'ระบบ';

  @override
  String get light => 'สว่าง';

  @override
  String get dark => 'มืด';

  @override
  String get save => 'บันทึก';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get delete => 'ลบ';

  @override
  String get undo => 'เลิกทำ';

  @override
  String get shareDiagnosticLog => 'แชร์บันทึกข้อผิดพลาด';

  @override
  String get bought => 'ซื้อแล้ว';

  @override
  String get itemName => 'ชื่อ';

  @override
  String get inputNameRequired => 'กรอกชื่อ';

  @override
  String inputNameMin(int min) {
    return 'ชื่อต้องมีอย่างน้อย $min ตัวอักษร';
  }

  @override
  String inputNameMax(int max) {
    return 'ชื่อต้องไม่เกิน $max ตัวอักษร';
  }

  @override
  String get inputNameNeedsLetter =>
      'กรอกชื่อที่ถูกต้องและมีตัวอักษรอย่างน้อยหนึ่งตัว';

  @override
  String get inputQuantityRequired => 'กรอกจำนวน';

  @override
  String get inputQuantityInvalid => 'กรอกตัวเลขที่ถูกต้อง เช่น 2 หรือ 2.5';

  @override
  String get inputQuantityPositive => 'จำนวนต้องมากกว่า 0';

  @override
  String inputQuantityMax(int max) {
    return 'จำนวนต้องไม่เกิน $max';
  }

  @override
  String inputQuantityPrecision(int n) {
    return 'หน่วยนี้รองรับทศนิยมได้ไม่เกิน $n ตำแหน่ง';
  }

  @override
  String get inputUnitRequired => 'เลือกหน่วย';

  @override
  String inputUnitUnsupported(String unit) {
    return 'หน่วย $unit ไม่เหมาะกับสินค้านี้';
  }

  @override
  String get inputDateTooFar => 'วันที่ต้องไม่เกิน 10 ปีนับจากวันนี้';

  @override
  String get inputExpiredWarning => 'สินค้านี้หมดอายุแล้ว';

  @override
  String inputIntegerRange(int min, int max) {
    return 'กรอกตัวเลขระหว่าง $min ถึง $max';
  }

  @override
  String get inputPhotoUnsupported => 'รูปแบบไม่รองรับ ใช้ JPG, PNG หรือ WebP';

  @override
  String inputPhotoTooLarge(int max) {
    return 'รูปภาพมีขนาดเกิน $max MB';
  }

  @override
  String get inputPhotoUnreadable => 'อ่านรูปภาพไม่ได้ โปรดเลือกรูปอื่น';

  @override
  String get inputReviewFields => 'ตรวจสอบช่องที่ทำเครื่องหมาย';

  @override
  String get duplicateTitle => 'มีสินค้าที่มีรูปแบบเดียวกันอยู่แล้ว';

  @override
  String get duplicateSum => 'เพิ่มไปยังรายการเดิม';

  @override
  String get duplicateSeparate => 'สร้างแยกต่างหาก';

  @override
  String get openSettings => 'เปิดการตั้งค่า';

  @override
  String get inputPhotoPermission =>
      'ปิดสิทธิ์การเข้าถึงอยู่ โปรดเปิดการตั้งค่าเพื่ออนุญาต';

  @override
  String get category => 'หมวดหมู่';

  @override
  String get quantity => 'จำนวน';

  @override
  String get location => 'ตำแหน่ง';

  @override
  String get faq => 'คำถามที่พบบ่อย';

  @override
  String get terms => 'ข้อกำหนดและเงื่อนไข';

  @override
  String get privacy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get aboutAlacena => 'เกี่ยวกับ Alacena';

  @override
  String get aboutInnovatech => 'เกี่ยวกับ Innovatech';

  @override
  String get noRecipes => 'ไม่มีเมนูสำหรับช่วงเวลานี้';

  @override
  String get freeOffline => 'ฟรี ไม่มีโฆษณา และใช้งานแบบออฟไลน์ได้';

  @override
  String homeSummary(String count) {
    return 'จัดครัวในแบบของคุณ มี $count รายการในบ้าน';
  }

  @override
  String get pantryDescription => 'ดูและจัดระเบียบอาหารของคุณ';

  @override
  String get shoppingDescription =>
      'จดสิ่งที่ต้องซื้อแล้วเพิ่มไปยังห้องเก็บอาหาร';

  @override
  String get dishIdeasDescription =>
      'ไอเดียอาหารโดมินิกันจากวัตถุดิบที่มีในบ้าน';

  @override
  String get informationDescription => 'ข้อมูล ความช่วยเหลือ และข้อกำหนด';

  @override
  String get quickRegistration => 'เพิ่มรายการด่วน';

  @override
  String get unitOptional => 'หน่วย';

  @override
  String get chooseGallery => 'เลือกจากแกลเลอรี';

  @override
  String get takePhoto => 'ถ่ายภาพ';

  @override
  String get addPhoto => 'เพิ่มรูปภาพ';

  @override
  String get addPhotoOptional => 'เพิ่มรูปภาพ (ไม่บังคับ)';

  @override
  String get photoSelected => 'เลือกรูปภาพแล้ว';

  @override
  String expirationDate(String date) {
    return 'หมดอายุ $date';
  }

  @override
  String get addExpirationOptional => 'เพิ่มวันหมดอายุ (ไม่บังคับ)';

  @override
  String get emptyShopping => 'รายการซื้อของว่างเปล่า';

  @override
  String get assumedBasicsTitle => 'วัตถุดิบพื้นฐานที่ถือว่ามี';

  @override
  String get assumedBasicsDescription =>
      'วัตถุดิบที่เปิดใช้งานจะถือว่ามีสำหรับการแนะนำเมนู แม้ไม่ได้บันทึกไว้ในห้องเก็บอาหาร';

  @override
  String get dishTimeDescription => 'แนะนำตามวัตถุดิบและช่วงเวลา';

  @override
  String get onlyOneMissing => 'ขาดวัตถุดิบเพียง 1 อย่าง';

  @override
  String matchPercentage(int percent) {
    return 'ตรงกัน $percent%';
  }

  @override
  String get optionalIngredient => 'ไม่บังคับ';

  @override
  String get expirationNotificationTitle => 'Alacena: ตรวจสอบอาหารของคุณ';

  @override
  String expirationNotificationBody(String name) {
    return '$name หมดอายุวันนี้';
  }

  @override
  String get expirationChannelName => 'การแจ้งเตือนวันหมดอายุ';

  @override
  String get expirationChannelDescription =>
      'การแจ้งเตือนในอุปกรณ์เกี่ยวกับวันหมดอายุของอาหาร';

  @override
  String loadingFailed(String error) {
    String _temp0 = intl.Intl.selectLogic(error, {'other': ''});
    return '$_temp0โหลดข้อมูลนี้ไม่สำเร็จ โปรดลองอีกครั้ง';
  }

  @override
  String get categoryGroceries => 'ของชำ';

  @override
  String get categoryMeat => 'เนื้อสัตว์';

  @override
  String get categoryDairy => 'ผลิตภัณฑ์นม';

  @override
  String get categoryGrains => 'ธัญพืช';

  @override
  String get categorySpices => 'เครื่องเทศ';

  @override
  String get categoryCondiments => 'เครื่องปรุง';

  @override
  String get categoryBeverages => 'เครื่องดื่ม';

  @override
  String get categoryCleaning => 'ผลิตภัณฑ์ทำความสะอาด';

  @override
  String get categoryOther => 'อื่น ๆ';

  @override
  String get backupCopy =>
      'กู้คืนข้อมูลสำรอง\nวันที่: [%date%] - โครงสร้าง: [%schema%] - [%photoSummary%] การดำเนินการนี้จะแทนที่ข้อมูล Alacena ปัจจุบัน หากการตรวจสอบขั้นสุดท้ายล้มเหลว ระบบจะกู้คืนฐานข้อมูลก่อนหน้าให้หากทำได้\nรูปภาพที่รวมอยู่: [%count%] รูป\nข้อมูลสำรองรุ่นเก่านี้ไม่มีรูปภาพ\nการสำรองข้อมูล\nข้อมูลสำรองถูกสร้างและจัดเก็บในเครื่อง ข้อมูลสำรองอัตโนมัติจะอยู่ในพื้นที่ส่วนตัวของแอป กรุณาส่งออกเพื่อเก็บไว้นอกอุปกรณ์ ระบบ Android จะกำหนดเวลาการทำงานอัตโนมัติ\nสำรองข้อมูลอัตโนมัติ\nสำรองอัตโนมัติล่าสุด\nข้อผิดพลาด: [%error%]\nยังไม่มีการสำรองข้อมูลอัตโนมัติที่เสร็จสมบูรณ์\nความถี่\nรายวัน\nรายสัปดาห์\nจำนวนสำรองอัตโนมัติที่เก็บไว้\nสร้างและส่งออกข้อมูลสำรอง\nกู้คืนข้อมูลสำรอง\nข้อมูลสำรองประกอบด้วยฐานข้อมูลและรูปภาพที่บันทึกไว้ในแอป ระบบจะเก็บสำรองอัตโนมัติตามจำนวนที่เลือก รวมถึงส่งออกด้วยตนเองได้สูงสุด 5 รายการ การถอนการติดตั้งอาจลบข้อมูลสำรองในเครื่องทั้งหมด\nไฟล์ไม่ถูกต้องหรือมีขนาดเกิน 64 MB\nไม่สามารถเปิดหน้าต่างเลือกไฟล์: [%error%]\nไม่สามารถอ่านไฟล์: [%error%]\nข้อมูลสำรองไม่ถูกต้อง: [%error%]\nไม่สามารถกู้คืนข้อมูลสำรอง: [%error%]\nกู้คืนข้อมูลสำรองเรียบร้อยแล้ว\nไม่สามารถสร้างข้อมูลสำรอง: [%error%]\nสร้างข้อมูลสำรองแล้ว โปรดเก็บไว้ในที่ปลอดภัย\nไม่สามารถอัปเดตกำหนดเวลาอัตโนมัติ: [%error%]\nกู้คืน\nข้อมูลสำรอง Alacena';

  @override
  String get soundCopy =>
      'ไม่สามารถโหลดการตั้งค่าเสียงได้\nเอฟเฟกต์เสียง\nไม่สามารถบันทึก: [%error%]\nระดับเสียงเอฟเฟกต์';

  @override
  String get infoCopy =>
      'พัฒนาโดย Innovatech\nโลโก้อย่างเป็นทางการของ Alacena\nข้อมูลทางกฎหมาย\nการใช้ปัญญาประดิษฐ์\nกิตติกรรมประกาศ\nใบอนุญาตโอเพนซอร์ส\nดูใบอนุญาตที่รวมอยู่\nดูใบอนุญาตของ Flutter, Dart และไลบรารีที่ใช้ใน Alacena\nแสดงใบอนุญาต\nเวอร์ชัน 1.0.0 - พัฒนาโดย Innovatech\nหากมีความแตกต่าง ให้ยึดตามฉบับภาษาสเปนเป็นหลัก\nอ่านฉบับเต็มบนเว็บ\nกิตติกรรมประกาศและแหล่งที่มา';

  @override
  String get aboutAlacenaCopy =>
      'Alacena คืออะไร\nAlacena เป็นแอปออฟไลน์ฟรี ไม่มีโฆษณา สำหรับจัดการคลังอาหาร รายการซื้อของ และเมนูโดมินิกันบนอุปกรณ์ของคุณ\nวัตถุประสงค์\nช่วยให้ครอบครัวติดตามวัตถุดิบที่มี ลดขยะอาหาร และวางแผนซื้อของรวมถึงมื้ออาหารได้ง่ายขึ้น\nฟีเจอร์หลัก\nคลังอาหาร รายการซื้อของ ประวัติ สูตรอาหารและเมนู การแจ้งเตือนในเครื่อง การสำรองข้อมูลในเครื่อง และการตั้งค่าภาษา รูปลักษณ์ และเสียง\nข้อดี\nข้อมูลของคุณอยู่บนอุปกรณ์ ใช้งานได้โดยไม่ต้องใช้อินเทอร์เน็ต และช่วยให้ตัดสินใจซื้อหรือทำอาหารได้รวดเร็ว\nเวอร์ชัน\nเวอร์ชัน 1.0.0 - พัฒนาโดย Innovatech';

  @override
  String get aboutInnovatechCopy =>
      'เราคือใคร\nInnovatech พัฒนาแอป แพลตฟอร์ม และโซลูชันดิจิทัลจากบานี เปราเวีย สาธารณรัฐโดมินิกัน\nพันธกิจ\nสร้างสรรค์โซลูชันดิจิทัลที่มีประโยชน์ เข้าถึงง่าย และเชื่อถือได้ เพื่อช่วยให้กิจวัตรประจำวันสะดวกขึ้น\nวิสัยทัศน์\nนำเทคโนโลยีเข้าถึงผู้คนมากขึ้นผ่านผลิตภัณฑ์ที่เรียบง่ายและตอบโจทย์ผู้ใช้\nบริการ\nพัฒนาซอฟต์แวร์ แอปมือถือ แพลตฟอร์มเว็บ และโซลูชันดิจิทัล\nติดต่อ\nอีเมล: innovatech.1801@gmail.com | เว็บไซต์: https://innovatech1801.netlify.app/\nเวอร์ชันและการสนับสนุน\nดูเว็บไซต์ทางการสำหรับเวอร์ชัน การสนับสนุน และช่องทางติดต่อ ใบอนุญาตประกอบธุรกิจที่เชื่อมโยงเป็นเพียงข้อมูลระบุเชิงพาณิชย์อย่างไม่เป็นทางการ มิใช่ใบอนุญาตจากรัฐหรือการจดทะเบียนพาณิชย์';

  @override
  String get innovatechLinkLabels =>
      'เว็บไซต์ทางการ\nนโยบายความเป็นส่วนตัว\nข้อกำหนด\nประกาศทางกฎหมาย\nใบอนุญาตเชิงพาณิชย์ (ระบุอย่างไม่เป็นทางการ)';

  @override
  String get noteLabel => 'บันทึกเพิ่มเติม';

  @override
  String get noteOptional => 'ไม่บังคับ';

  @override
  String get noteSemanticLabel => 'หมายเหตุ ไม่บังคับ';

  @override
  String noteCounter(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String noteTooLong(int max) {
    return 'หมายเหตุต้องไม่เกิน $max อักขระ';
  }

  @override
  String get editItem => 'แก้ไขรายการ';

  @override
  String get shareShoppingList => 'แชร์รายการซื้อของ';

  @override
  String get quickAddWithNote => 'เพิ่มพร้อมหมายเหตุ';

  @override
  String get addNote => 'เพิ่มหมายเหตุ';

  @override
  String get faqCopy =>
      'เพิ่มสินค้าอย่างไร?\nในหน้าคลังอาหาร แตะ เพิ่ม แล้วกรอกชื่อ หมวดหมู่ จำนวน และหน่วย\nบันทึกการซื้ออย่างไร?\nในหน้ารายการซื้อของ ให้ติ๊กรายการที่ซื้อแล้ว หรือดูประวัติการซื้อเพื่อตรวจสอบรายการที่บันทึก\nสร้างหมวดหมู่อย่างไร?\nขณะสร้างหรือแก้ไขสินค้า ให้เลือกหมวดหมู่ที่มีอยู่ที่ตรงกับสินค้ามากที่สุด\nย้ายสินค้าอย่างไร?\nแก้ไขสินค้าเพื่ออัปเดตตำแหน่งหรือจำนวน หรือดูประวัติความเคลื่อนไหวในคลังอาหาร\nกู้คืนข้อมูลอย่างไร?\nไปที่ การตั้งค่า > การสำรองข้อมูล แล้วเลือก กู้คืนข้อมูลสำรอง เพื่อนำเข้าไฟล์ .alacena';

  @override
  String get privacyCopy =>
      'การจัดการคลังสินค้า\nAlacena จัดเก็บคลังอาหาร รายการซื้อของ และบันทึกไว้ในเครื่องเพื่อให้คุณจัดการครัวได้สะดวก\nข้อมูลที่จัดเก็บ\nแอปอาจจัดเก็บชื่อสินค้า จำนวน หมวดหมู่ รูปภาพ บันทึก และการตั้งค่าไว้บนอุปกรณ์\nการสำรองข้อมูล\nคุณสามารถสร้างไฟล์สำรอง .alacena ในเครื่องได้ โดยข้อมูลจะออกจากอุปกรณ์เมื่อคุณเลือกส่งออกเท่านั้น\nการซิงค์\nเวอร์ชันนี้ไม่มีการซิงค์คลาวด์อัตโนมัติหรือส่งข้อมูลไปยังเซิร์ฟเวอร์ของ Innovatech\nเว็บไซต์และการสนับสนุนของ Innovatech\nหากติดต่อ Innovatech ผ่านเว็บหรืออีเมล นโยบายความเป็นส่วนตัวของช่องทางนั้นจะมีผลบังคับใช้';

  @override
  String get termsCopy =>
      'การใช้งานแอป\nAlacena มีให้ใช้งานส่วนบุคคล/ในเครื่อง เพื่อจัดการคลังสินค้า การซื้อของ และสูตรอาหารอย่างถูกต้องและรับผิดชอบ\nการจัดเก็บในเครื่อง\nข้อมูลถูกเก็บไว้ในเครื่องของคุณ คุณมีหน้าที่ดูแลความปลอดภัยของอุปกรณ์และไฟล์สำรองที่ส่งออก\nการซิงค์\nเวอร์ชันปัจจุบันไม่ซิงค์ข้อมูลขึ้นคลาวด์และไม่ส่งคลังสินค้าของคุณโดยอัตโนมัติ\nความรับผิดชอบด้านข้อมูล\nกรุณาตรวจสอบวันหมดอายุ อาการแพ้ สภาพอาหาร และความปลอดภัยก่อนบริโภคหรือปรุงอาหารทุกครั้ง\nทรัพย์สินทางปัญญาและการเปลี่ยนแปลง\nเครื่องหมาย การออกแบบ และซอฟต์แวร์ของ Alacena เป็นกรรมสิทธิ์ของ Innovatech หรือผู้ให้สิทธิ์ Innovatech อาจอัปเดตแอปและข้อกำหนดนี้ได้';

  @override
  String get aiDisclosureCopy =>
      'Alacena ไม่ได้ประมวลผลโมเดลปัญญาประดิษฐ์ และไม่ส่งข้อมูลคลังสินค้าไปยังบริการ AI คำแนะนำเมนูคำนวณในเครื่องโดยเปรียบเทียบวัตถุดิบที่มีกับช่วงเวลาของวัน\nระหว่างการพัฒนาได้มีการใช้เครื่องมือ AI เพื่อช่วยเขียนโค้ดและเรียบเรียงข้อความ ทั้งนี้ Innovatech ยังคงรับผิดชอบในการตรวจสอบซอฟต์แวร์และเนื้อหาที่เผยแพร่ สูตรอาหารมีไว้เพื่อเป็นข้อมูล โปรดตรวจสอบวัตถุดิบ อาการแพ้ วันหมดอายุ และความปลอดภัยในการปรุง';

  @override
  String externalLinkFailed(String url) {
    return 'ไม่สามารถเปิดลิงก์: $url';
  }

  @override
  String get notifications => 'การแจ้งเตือน';

  @override
  String get noPendingNotifications => 'ไม่มีการแจ้งเตือนวันหมดอายุที่ค้างอยู่';

  @override
  String expiredDate(String date) {
    return 'หมดอายุ $date';
  }

  @override
  String get backupFrequency => 'ความถี่ในการสำรองข้อมูลอัตโนมัติ';

  @override
  String get backupNever => 'ไม่ทำ';

  @override
  String get backupDaily => 'ทุกวัน';

  @override
  String get backupWeekly => 'ทุกสัปดาห์';

  @override
  String get backupMonthly => 'ทุกเดือน';

  @override
  String get backupEveryThreeMonths => 'ทุก 3 เดือน';

  @override
  String backupEveryNDays(int days) {
    return 'ทุก $days วัน';
  }

  @override
  String get backupCustomDays => 'จำนวนวันระหว่างการสำรอง';

  @override
  String get backupLast => 'สำรองล่าสุด';

  @override
  String get backupNext => 'สำรองถัดไป';

  @override
  String get retry => 'ลองอีกครั้ง';

  @override
  String get dishDescriptionTitle => 'คำอธิบาย';

  @override
  String get dishIngredientsTitle => 'ส่วนผสม';

  @override
  String get dishRecipeTitle => 'สูตรอาหาร';

  @override
  String get locrioVariantsTitle => 'สูตรโลคริโอแบบต่างๆ';

  @override
  String get baseRecipeTitle => 'สูตรหลัก';

  @override
  String get relatedRecipesTitle => 'สูตรที่เกี่ยวข้อง';

  @override
  String get variantLabel => 'สูตรย่อย';

  @override
  String get backupCustomRange => 'กรอกจำนวน 1 ถึง 365';

  @override
  String get backupRetentionWarning =>
      'เมื่อถึงขีดจำกัด ระบบจะลบข้อมูลสำรองอัตโนมัติที่เก่าที่สุดโดยอัตโนมัติ';

  @override
  String backupRetentionDeleteConfirm(int count) {
    return 'มีสำรองอัตโนมัติที่ใช้งานได้ $count รายการเกินขีดจำกัดใหม่ ลบ $count รายการที่เก่าที่สุดหรือไม่? การส่งออกด้วยตนเองและสำรองก่อนกู้คืนจะไม่ได้รับผลกระทบ';
  }

  @override
  String backupRetentionEvent(String date, int count) {
    return 'ลบข้อมูลสำรองวันที่ $date เนื่องจากขีดจำกัด $count รายการ';
  }

  @override
  String get shareRecipe => 'แชร์สูตรอาหาร';

  @override
  String get purchaseHistory => 'ประวัติการซื้อ';

  @override
  String get purchaseHistoryEmpty => 'ยังไม่มีรายการซื้อในประวัติ';

  @override
  String get purchaseReversalPrompt =>
      'ยกเลิกการซื้อนี้และเพิ่มรายการกลับไปยังรายการของคุณหรือไม่';

  @override
  String get purchaseReversalConflict =>
      'ยกเลิกไม่ได้เนื่องจากสต็อกเปลี่ยนแปลงหลังการซื้อ ไม่มีการแก้ไขข้อมูล';

  @override
  String get purchaseReversalSuccess =>
      'ยกเลิกการซื้อแล้ว และเพิ่มรายการกลับไปยังรายการของคุณแล้ว';

  @override
  String get deletePurchasePrompt => 'ลบรายการซื้อนี้หรือไม่';

  @override
  String get newRecipe => 'สูตรใหม่';

  @override
  String get recipeNameSemantic => 'ชื่อสูตรอาหาร จำเป็นต้องระบุ';

  @override
  String get recipeDescriptionLimit => 'ไม่เกิน 500 ตัวอักษร';

  @override
  String get recipeMealTypes => 'มื้ออาหาร';

  @override
  String get recipeServings => 'จำนวนที่เสิร์ฟ';

  @override
  String get recipePrepTime => 'เวลาเตรียม (นาที)';

  @override
  String get recipeCookTime => 'เวลาปรุง (นาที)';

  @override
  String get recipeDifficulty => 'ระดับความยาก';

  @override
  String get recipeEasy => 'ง่าย';

  @override
  String get recipeMedium => 'ปานกลาง';

  @override
  String get recipeHard => 'ยาก';

  @override
  String get favoriteRecipe => 'รายการโปรด';

  @override
  String get recipeFindIngredient => 'ค้นหาวัตถุดิบ';

  @override
  String get recipeIngredientQuantity => 'ปริมาณ';

  @override
  String get recipeAtTaste => 'ตามชอบ';

  @override
  String get recipeStepLimit => 'แต่ละขั้นตอนต้องมีความยาว 1–500 ตัวอักษร';

  @override
  String get recipeNoteLimit => 'ไม่เกิน 1000 ตัวอักษร';

  @override
  String get recipeBreakfast => 'อาหารเช้า';

  @override
  String get recipeLunch => 'อาหารกลางวัน';

  @override
  String get recipeDinner => 'อาหารเย็น';

  @override
  String get recipeAnytime => 'เวลาใดก็ได้';

  @override
  String get recipeDraftQuestion =>
      'พบฉบับร่างที่บันทึกไว้ ต้องการแก้ไขต่อหรือไม่?';

  @override
  String get recipeContinueDraft => 'แก้ไขต่อ';

  @override
  String get recipeDiscardDraft => 'ละทิ้งฉบับร่าง';

  @override
  String get recipeDiscardChanges => 'ละทิ้งการเปลี่ยนแปลงหรือไม่?';

  @override
  String recipeSimilarPrompt(String name) {
    return 'คุณหมายถึง «$name» ใช่หรือไม่?';
  }

  @override
  String get recipeNameDuplicatePrompt =>
      'คุณมีสูตรอาหารชื่อนี้อยู่แล้ว บันทึกต่อไปหรือไม่?';

  @override
  String get recipeSaveFailed => 'ไม่สามารถบันทึกสูตรอาหารได้ กรุณาลองใหม่';

  @override
  String get recipeLoadFailed => 'ไม่สามารถโหลดสูตรอาหารได้';

  @override
  String get recipeIngredientLimit => 'สูงสุด 60 วัตถุดิบ';

  @override
  String get moveUp => 'เลื่อนขึ้น';

  @override
  String get moveDown => 'เลื่อนลง';

  @override
  String get recipeAliases => 'ชื่อเรียกอื่น คั่นด้วยเครื่องหมายจุลภาค';

  @override
  String get recipeSaved => 'บันทึกสูตรอาหารแล้ว';

  @override
  String get recipeDraftTitle => 'ร่างสูตรอาหาร';

  @override
  String get recipeCreateIngredient => 'สร้างวัตถุดิบ';

  @override
  String get recipeDefaultUnit => 'หน่วยเริ่มต้น';

  @override
  String get recipeNameDuplicate => 'ชื่อสูตรอาหารนี้มีอยู่แล้ว';

  @override
  String get recipeAddIngredient => 'เพิ่มวัตถุดิบ';

  @override
  String get recipeAddStep => 'เพิ่มขั้นตอน';

  @override
  String get recipeUnsavedQuestion =>
      'การเปลี่ยนแปลงของคุณจะถูกบันทึกเป็นฉบับร่างในเครื่อง';

  @override
  String get recipeEdit => 'แก้ไขสูตร';

  @override
  String get favoritesOnly => 'เฉพาะรายการโปรด';

  @override
  String get noFavoriteDishes => 'คุณยังไม่มีเมนูโปรด';

  @override
  String get allFilter => 'ทั้งหมด';

  @override
  String get breakfastFilter => 'อาหารเช้า';

  @override
  String get lunchFilter => 'อาหารกลางวัน';

  @override
  String get snackFilter => 'ของว่าง';

  @override
  String get dinnerFilter => 'อาหารเย็น';

  @override
  String get drinksFilter => 'เครื่องดื่ม';

  @override
  String get dessertsFilter => 'ของหวาน';

  @override
  String get snacksFilter => 'อาหารว่าง';

  @override
  String get close => 'ปิด';

  @override
  String get edit => 'แก้ไข';

  @override
  String get expirationLabel => 'วันหมดอายุ';

  @override
  String get pantrySingleProduct => 'บันทึกแล้ว 1 รายการ';

  @override
  String pantryMultipleProducts(int count) {
    return 'บันทึกแล้ว $count รายการ';
  }

  @override
  String pantryFilteredCount(int shown, int total) {
    return 'แสดง $shown จาก $total';
  }

  @override
  String get pantrySearchHint => 'ค้นหาตามชื่อ หมวดหมู่ ตำแหน่ง หรือบันทึก';

  @override
  String get clearSearch => 'ล้างการค้นหา';

  @override
  String get filtersLabel => 'ตัวกรอง';

  @override
  String get clearFilters => 'ล้างตัวกรอง';

  @override
  String get filterExpired => 'หมดอายุแล้ว';

  @override
  String get filterExpiringSoon => 'ใกล้หมดอายุ';

  @override
  String get filterNoExpiration => 'ไม่มีวันหมดอายุ';

  @override
  String get quantityAvailable => 'มีอยู่ (> 1)';

  @override
  String get quantityLow => 'เหลือน้อย (≤ 1)';

  @override
  String get quantityOut => 'หมดแล้ว';

  @override
  String get noFilterResults =>
      'ไม่พบสินค้าที่ตรงกับเงื่อนไขหรือตัวกรองปัจจุบัน';

  @override
  String get viewPhoto => 'ดูรูปภาพ';

  @override
  String get zoomReset => 'รีเซ็ตการซูม';

  @override
  String get imageLoadFailed => 'ไม่สามารถโหลดรูปภาพได้';

  @override
  String get recommendedDrinkTitle => 'เครื่องดื่มแนะนำ';

  @override
  String get recommendedDishTitle => 'เมนูแนะนำ';

  @override
  String get pairingReasonCitrusSavory =>
      'ความเปรี้ยวสดชื่นของซิตรัสช่วยตัดเลี่ยนและสมดุลอาหารรสเข้มและของทอด';

  @override
  String get pairingReasonCitrusSeafood =>
      'กลิ่นหอมของซิตรัสช่วยชูความสดใหม่ของปลาและอาหารทะเล';

  @override
  String get pairingReasonWarmBreakfast =>
      'กลิ่นหอมอุ่นๆ ของเครื่องคั่วเข้ากันดีกับอาหารเช้าและของว่าง';

  @override
  String get pairingReasonWarmDessert =>
      'รสสัมผัสอุ่นนุ่มเข้ากันอย่างลงตัวกับของหวานแบบดั้งเดิม';

  @override
  String get pairingReasonHerbalLight =>
      'กลิ่นสมุนไพรที่ผ่อนคลายเข้ากันดีกับอาหารจานเบาและซุปร้อน';

  @override
  String get pairingReasonSmoothieSavory =>
      'ความหอมหวานเนื้อเนียนของผลไม้ช่วยตัดรสกับอาหารว่างรสเค็มได้อย่างลงตัว';

  @override
  String get pairingReasonEarthyBalanced =>
      'เติมความสดชื่นตามธรรมชาติและความลงตัวอ่อนโยนให้มื้อประจำวัน';

  @override
  String get pairingReasonFestiveRoast =>
      'กลิ่นเครื่องเทศช่วยยกระดับของหวานดั้งเดิมและเนื้ออบ';

  @override
  String get pairingReasonGeneral => 'การจับคู่ที่สดชื่นและสมดุลสำหรับเมนูนี้';

  @override
  String recipeMinutesShort(int minutes) {
    return '$minutes นาที';
  }

  @override
  String get idealDish => 'เมนูที่เหมาะที่สุด';

  @override
  String get idealDishSubtitle => 'เข้ากันดีที่สุดกับคลังอาหารของคุณ';

  @override
  String get randomDishTitle => 'สุ่มเมนู';

  @override
  String get randomDishSubtitle => 'ให้เมนูสุ่มสร้างความประหลาดใจให้คุณ';

  @override
  String get toastMarkedBought => 'ทำเครื่องหมายว่าซื้อแล้ว';

  @override
  String get toastShoppingDeleted => 'ลบรายการแล้ว';

  @override
  String get toastPantryAdded => 'เพิ่มลงในคลังอาหารแล้ว';

  @override
  String get toastPantryDeleted => 'นำออกจากคลังอาหารแล้ว';

  @override
  String get toastChangesSaved => 'บันทึกการเปลี่ยนแปลงแล้ว';

  @override
  String get toastShoppingAdded => 'เพิ่มลงในรายการซื้อของแล้ว';

  @override
  String get toastIngredientsAdded => 'เพิ่มวัตถุดิบลงในรายการซื้อของแล้ว';

  @override
  String get toastMarkedOutOfStock => 'ทำเครื่องหมายว่าหมดแล้ว';

  @override
  String get toastRecipeDeleted => 'ลบสูตรอาหารแล้ว';

  @override
  String get toastActionFailed => 'ไม่สามารถดำเนินการได้';

  @override
  String get contextViewDetails => 'ดูรายละเอียด';

  @override
  String get contextEditInfo => 'แก้ไขข้อมูล';

  @override
  String get contextEditQuantity => 'แก้ไขจำนวน';

  @override
  String get contextUpdateInfo => 'อัปเดตข้อมูล';

  @override
  String get contextMarkOutOfStock => 'ทำเครื่องหมายว่าหมดแล้ว';

  @override
  String get contextMarkBought => 'ทำเครื่องหมายว่าซื้อแล้ว';

  @override
  String get contextAddToShopping => 'เพิ่มลงในรายการซื้อของ';

  @override
  String get contextAddToPantry => 'เพิ่มลงในคลังอาหาร';

  @override
  String get contextViewRecipe => 'ดูสูตรฉบับเต็ม';

  @override
  String get contextAddFavorite => 'เพิ่มในรายการโปรด';

  @override
  String get contextRemoveFavorite => 'นำออกจากรายการโปรด';

  @override
  String get contextAddIngredientsToShopping =>
      'เพิ่มวัตถุดิบลงในรายการซื้อของ';

  @override
  String get contextShare => 'แชร์';

  @override
  String get contextViewInfo => 'ดูข้อมูล';

  @override
  String get variantsTitle => 'สูตรย่อย';

  @override
  String get shoppingSearchHint => 'ค้นหาตามชื่อ หมวดหมู่ หน่วย หรือบันทึก';

  @override
  String get filterPending => 'รอดำเนินการ';

  @override
  String get filterBought => 'ซื้อแล้ว';

  @override
  String get filterToday => 'วันนี้';

  @override
  String get filterLast7Days => '7 วันที่ผ่านมา';

  @override
  String get filterOlder => 'เก่ากว่า';

  @override
  String get noShoppingFilterResults =>
      'ไม่มีรายการที่ตรงกับการค้นหาหรือตัวกรองที่ใช้งาน';

  @override
  String get shoppingSingleItem => '1 รายการในลิสต์';

  @override
  String shoppingMultipleItems(int count) {
    return '$count รายการในลิสต์';
  }

  @override
  String get generalSettings => 'การตั้งค่าทั่วไป';

  @override
  String get legalAndSupport => 'ข้อมูลทางกฎหมายและการสนับสนุน';

  @override
  String get appliancesTitle => 'เครื่องใช้ในครัว';

  @override
  String get appliancesDescription =>
      'จัดการเครื่องใช้ในครัวเพื่อรับคำแนะนำสูตรอาหารที่เหมาะกับคุณ';

  @override
  String get soundsTitle => 'เสียง';

  @override
  String get creditsTitle => 'กิตติกรรมประกาศ';

  @override
  String get legalHubTitle => 'ศูนย์กฎหมายและกิตติกรรมประกาศ';

  @override
  String get openSourceLicensesTitle => 'ใบอนุญาตโอเพนซอร์ส';

  @override
  String get usageGuideTitle => 'คู่มือการใช้งาน';

  @override
  String get contactSupportTitle => 'ติดต่อและสนับสนุน';

  @override
  String get backupsTitle => 'การสำรองข้อมูล';

  @override
  String get innovatechTermsTitle => 'ข้อกำหนด Innovatech';

  @override
  String get innovatechPrivacyTitle => 'ความเป็นส่วนตัว Innovatech';

  @override
  String get deviceDataPrivacyNote =>
      'ข้อมูลของคุณจะอยู่บนอุปกรณ์ คุณสามารถส่งออกฐานข้อมูลและรูปภาพที่เกี่ยวข้องได้';

  @override
  String get searchFoodHint => 'ค้นหาอาหาร...';

  @override
  String get withPhotoFilter => 'มีรูปภาพ';

  @override
  String get missingFirstSort => 'ขาดก่อน';

  @override
  String get noResultsLabel => 'ไม่พบผลลัพธ์';

  @override
  String get selectOptionLabel => 'เลือกตัวเลือก';

  @override
  String get searchOptionHint => 'ค้นหาตัวเลือก...';
}
