extension ManualCharacterConverter on String {
  // bu dosyanın amacı karakter değişimi yapmaktır. türkçe karakterler apide sorun çıkartmıştı oyüzden.
  String toSimpleEnglishChars() {
    var text = this;

    text = text.toLowerCase();

    const turkishMap = {
      'ı': 'i',
      'ğ': 'g',
      'ü': 'u',
      'ş': 's',
      'ö': 'o',
      'ç': 'c',
    };

    turkishMap.forEach((key, value) {
      text = text.replaceAll(key, value);
    });

    return text.trim();
  }
}
