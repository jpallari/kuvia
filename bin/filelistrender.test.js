const renderFileList = require('./filelistrender');

test('file names are escaped in the image list', async () => {
  const files = ['q"];globalThis.PWNED=1;$x=[".jpg', '</script><b>.jpg'];
  const js = await renderFileList({}, () => Promise.resolve(files));
  expect(js).not.toContain('</script>');
  const window = {};
  new Function('window', js)(window);
  expect(window).toStrictEqual({ kuviaimagelist: files });
});

test('JSON source URL is escaped', async () => {
  const js = await renderFileList({ json: 'a"b</script>' }, () =>
    Promise.resolve([]),
  );
  expect(js).toBe('window.kuviaimagelist = "a\\"b\\u003c/script>";');
});
