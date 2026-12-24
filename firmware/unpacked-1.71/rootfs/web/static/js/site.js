function openNav() {
  $('.sidenav').addClass('active');
  $('.overlay').css('display', 'block');
  $('body').css('overflow', 'hidden');
  setTopScopeByScopeName('Navbar');
  $('.sub').each(function () {
    if ($(this).hasClass('menu-close')) {
      $(this).attr('inert', true);
    } else if ($(this).hasClass('menu-open')) {
      $(this).removeAttr('inert');
    }
  });

}

function closeNav() {
  $('.sidenav').removeClass('active');
  $('.overlay').css('display', 'none');
  $('body').css('overflow', 'auto');
  $('.sidenav .sub').addClass('menu-close');
  closeScope('Navbar');
}

function hidePassword(id) {
  $('#' + id).attr('type', 'password');
  $('#' + id)
    .parent()
    .siblings()
    .find('span.icon-visibility-off-disable')
    .addClass('icon-visibility-on')
    .removeClass('icon-visibility-off-disable');
}

function showPassword(id) {
  $('#' + id).attr('type', 'text');
  $('#' + id)
    .parent()
    .siblings()
    .find('span.icon-visibility-on')
    .addClass('icon-visibility-off-disable')
    .removeClass('icon-visibility-on');
}

function reloadOnF5(router) {
  document.onkeydown = function (event) {
    if (
      event.key == 'F5' ||
      event.code == 'F5' ||
      event.which == 116 ||
      event.keyCode == 116
    ) {
      event.returnValue = false;
      //router.push('/');
	  router.go(router.currentRoute)
    }
  };
}
let scopeStack = [];

function setTopScopeByScopeName(scopeName) {
  scopeStack = scopeStack.filter(name => name !== scopeName);
  scopeStack.push(scopeName);
  updateInertScopes();
}

function closeScope(scopeName) {
  scopeStack = scopeStack.filter(name => name !== scopeName);
  updateInertScopes();
}

function updateInertScopes() {
  const topScope = scopeStack[scopeStack.length - 1];

  $('[data-scope]').each(function () {
    const $el = $(this);
    const scope = $el.data('scope');
    if (scope === topScope) {
      $el.removeAttr('inert');
    } else {
      $el.attr('inert', true);
    }
  });
}
