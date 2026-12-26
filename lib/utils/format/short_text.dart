String shortText(String text) =>
    text.length <= 200 ? text : '${text.substring(0, 200)}...';
